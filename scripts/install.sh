#!/usr/bin/env sh
# 把本 repo 的技能安裝到各 AI agent 的個人層級 skill 目錄（macOS / Linux）。
# 用法：sh scripts/install.sh [--dry-run]
#
# 為什麼用「複製」而不是 symlink：只有 Codex 官方文件明寫會跟隨 symlink，其他工具沒有說明；
# 複製在所有工具上都能讀到，代價是 repo 更新後要重跑本腳本。
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
dry_run=0
[ "${1:-}" = "--dry-run" ] && dry_run=1

# 一律安裝：~/.agents/skills 是跨工具慣例目錄；~/.claude/skills 給 Claude Code（它不讀 ~/.agents/skills）
targets="$HOME/.agents/skills $HOME/.claude/skills"
# 只在該工具已安裝（設定目錄存在）時才安裝
[ -d "$HOME/.gemini" ] && targets="$targets $HOME/.gemini/config/skills"   # Antigravity
[ -d "$HOME/.cline" ] && targets="$targets $HOME/.cline/skills"            # Cline

for target in $targets; do
    echo "== $target"
    [ "$dry_run" -eq 0 ] && mkdir -p "$target"
    for skill_md in "$repo"/*/SKILL.md; do
        skill_dir=$(dirname "$skill_md")
        name=$(basename "$skill_dir")
        echo "   $name"
        [ "$dry_run" -eq 1 ] && continue
        # 先刪再複製，確保 repo 已刪除的檔案不會殘留
        rm -rf "${target:?}/$name"
        cp -R "$skill_dir" "$target/$name"
    done
done
echo "完成"
