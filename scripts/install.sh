#!/usr/bin/env sh
# 把本 repo 的技能，以及固定版本的 Google 官方 Android Skills，安裝到各 AI agent 的個人層級 skill 目錄。
# 適用 macOS、Linux、WSL、Windows 的 Git Bash（只用 POSIX sh 語法與 git、find、cp 等基本指令）。
# 用法：sh scripts/install.sh [--dry-run] [--no-official]
#
# 為什麼用「複製」而不是 symlink：只有 Codex 官方文件明寫會跟隨 symlink，其他工具沒有說明；
# 複製在所有工具上都能讀到，代價是 repo 更新後要重跑本腳本。
#
# 官方技能的版本固定在 scripts/official-skills.ref（tag 與 commit），每台電腦裝到的內容都相同；
# 下載後會核對 commit，tag 被改指向別的 commit 時不安裝。
set -eu

usage="用法：sh scripts/install.sh [--dry-run] [--no-official]"
repo=$(cd "$(dirname "$0")/.." && pwd)
dry_run=0
with_official=1
for arg in "$@"; do
    case "$arg" in
        --dry-run) dry_run=1 ;;
        --no-official) with_official=0 ;;
        -h|--help) echo "$usage"; exit 0 ;;
        *) echo "未知參數：$arg" >&2; echo "$usage" >&2; exit 2 ;;
    esac
done

# 目標目錄用換行分隔（而不是空白），HOME 含空白時（例如 Windows 使用者名稱有空格）才不會被拆開
nl='
'
targets="$HOME/.agents/skills${nl}$HOME/.claude/skills"
# 只在該工具已安裝（設定目錄存在）時才安裝，避免替沒用的工具建資料夾
if [ -d "$HOME/.gemini" ]; then targets="$targets${nl}$HOME/.gemini/config/skills"; fi   # Antigravity
if [ -d "$HOME/.cline" ]; then targets="$targets${nl}$HOME/.cline/skills"; fi            # Cline

tmp=""
cleanup() {
    if [ -n "$tmp" ]; then rm -rf "$tmp"; tmp=""; fi
}
trap cleanup EXIT
trap 'cleanup; exit 130' INT TERM

# ---- 下載官方技能（失敗只警告，仍會安裝本 repo 的技能）----
official_list=""     # 每行「技能名稱<TAB>來源資料夾」
official_note="未安裝（--no-official）"
if [ "$with_official" -eq 1 ]; then
    ref_file="$repo/scripts/official-skills.ref"
    # 去掉 \r：ref 檔在 Windows 被轉成 CRLF 時，tag 與 commit 尾端不能帶 \r
    ref=$(tr -d '\r' < "$ref_file" | awk 'NF { print $1; exit }')
    commit=$(tr -d '\r' < "$ref_file" | awk 'NF { print $2; exit }')
    if ! command -v git >/dev/null 2>&1; then
        official_note="未安裝：找不到 git"
    else
        tmp=$(mktemp -d 2>/dev/null || mktemp -d -t android-skills)
        echo "下載官方 Android Skills $ref ..."
        # core.autocrlf=false：保持官方檔案原本的 LF，不受各電腦 git 設定影響，安裝結果才會一致
        # core.longpaths=true：官方 repo 最深路徑約 155 字元，Windows 上加上暫存路徑可能超過 260 字元
        if git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$ref" \
            -c core.autocrlf=false -c core.longpaths=true \
            https://github.com/android/skills.git "$tmp/src"; then
            head=$(git -C "$tmp/src" rev-parse HEAD)
            if [ "$head" != "$commit" ]; then
                official_note="未安裝：tag $ref 指向 $head，與 official-skills.ref 記錄的 $commit 不符"
            else
                seen=" "
                skipped=""
                find "$tmp/src" -name SKILL.md -type f ! -path '*/.git/*' | sort > "$tmp/list"
                while IFS= read -r skill_md; do
                    dir=$(dirname "$skill_md")
                    name=$(basename "$dir")
                    # 與本 repo 技能同名時保留本 repo 版本；官方內部重名時只裝第一個
                    if [ -f "$repo/$name/SKILL.md" ]; then skipped="$skipped $name(與本 repo 同名)"; continue; fi
                    case "$seen" in *" $name "*) skipped="$skipped $name(官方內部重名)"; continue ;; esac
                    seen="$seen$name "
                    official_list="$official_list$name	$dir$nl"
                done < "$tmp/list"
                count=$(printf '%s' "$official_list" | grep -c . || true)
                official_note="$ref（$count 個）"
                if [ -n "$skipped" ]; then echo "警告：略過官方技能：$skipped" >&2; fi
            fi
        else
            official_note="未安裝：無法從 GitHub 下載（檢查網路或 git 設定）"
        fi
    fi
    case "$official_note" in 未安裝*) echo "警告：官方技能$official_note" >&2 ;; esac
fi

# 先刪再複製，確保來源已刪除的檔案（例如被移走的 references）不會殘留
copy_skill() {
    rm -rf "$2"
    cp -R "$1" "$2"
}

own_count=0
target_count=0
old_ifs=$IFS
IFS=$nl
for target in $targets; do
    IFS=$old_ifs
    target_count=$((target_count + 1))
    echo "== $target"
    if [ "$dry_run" -eq 0 ]; then mkdir -p "$target"; fi
    own_count=0
    for skill_md in "$repo"/*/SKILL.md; do
        skill_dir=$(dirname "$skill_md")
        name=$(basename "$skill_dir")
        own_count=$((own_count + 1))
        echo "   $name"
        if [ "$dry_run" -eq 0 ]; then copy_skill "$skill_dir" "$target/$name"; fi
    done
    if [ -n "$official_list" ]; then
        printf '%s' "$official_list" | while IFS='	' read -r name dir; do
            echo "   $name（官方）"
            if [ "$dry_run" -eq 0 ]; then copy_skill "$dir" "$target/$name"; fi
        done
    fi
    IFS=$nl
done
IFS=$old_ifs

suffix=""
if [ "$dry_run" -eq 1 ]; then suffix="（--dry-run，未寫入）"; fi
echo "完成：本 repo 技能 $own_count 個 + 官方技能 $official_note，裝到 $target_count 個目錄$suffix"
