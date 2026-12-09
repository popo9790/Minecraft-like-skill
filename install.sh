#!/usr/bin/env bash
# 把 skills/ 裡的每個 skill 用 symlink 裝進 ~/.claude/skills/。
# 用 symlink 的好處：改這個資料夾裡的 SKILL.md，Claude 馬上就吃得到新版。
#
#   ./install.sh              安裝
#   ./install.sh --uninstall  移除（只移除指向這個資料夾的 symlink）

set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
DEST_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

uninstall=false
[[ "${1:-}" == "--uninstall" ]] && uninstall=true

mkdir -p "$DEST_DIR"

for skill in "$SRC_DIR"/*/; do
  name="$(basename "$skill")"
  src="${skill%/}"
  dest="$DEST_DIR/$name"

  if $uninstall; then
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
      rm "$dest"
      echo "已移除 /$name"
    fi
    continue
  fi

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "已經裝好了 /$name"
  elif [[ -e "$dest" || -L "$dest" ]]; then
    echo "跳過 /$name：$dest 已經有別的東西了，不會覆蓋它" >&2
  else
    ln -s "$src" "$dest"
    echo "已安裝 /$name"
  fi
done
