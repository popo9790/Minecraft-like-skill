#!/usr/bin/env bash
# 把 skills/ 裡的每個 skill 用 symlink 裝進 ~/.claude/skills/。
# 用 symlink 的好處：改這個資料夾裡的 SKILL.md，Claude 馬上就吃得到新版。
#
#   ./install.sh              安裝
#   ./install.sh --uninstall  移除（只移除指向這個資料夾的 symlink）
#   ./install.sh --help       顯示說明

set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
DEST_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"

usage() {
  echo "用法：./install.sh [--uninstall | --help]"
  echo "  （不加參數）  安裝到 $DEST_DIR"
  echo "  --uninstall   移除這個資料夾裝進去的 skill"
  echo "  --help        顯示這段說明"
}

uninstall=false
case "$#:${1:-}" in
  0:) ;;
  1:--uninstall) uninstall=true ;;
  1:-h|1:--help) usage; exit 0 ;;
  *) echo "看不懂的參數：$*" >&2; usage >&2; exit 1 ;;
esac

if $uninstall; then
  [[ -d "$DEST_DIR" ]] || exit 0
  for dest in "$DEST_DIR"/*; do
    [[ -L "$dest" ]] || continue
    target="$(readlink "$dest")"
    name="$(basename "$dest")"
    # 指回這個資料夾的連結：包括已經改名或刪掉的 skill 留下的連結
    if [[ "$target" == "$SRC_DIR/"* ]]; then
      rm "$dest"
      echo "已移除 /$name"
    # 指向不存在位置的 */skills/<同名> 連結：可能是這個資料夾搬家前留下的，只提醒不刪
    elif [[ ! -e "$dest" && "$target" == */skills/"$name" ]]; then
      echo "提醒：$dest 指向不存在的 $target，可能是這個資料夾搬家前裝的。確認後可以手動刪掉。" >&2
    fi
  done
  exit 0
fi

mkdir -p "$DEST_DIR"

for skill in "$SRC_DIR"/*/; do
  name="$(basename "$skill")"
  src="${skill%/}"
  dest="$DEST_DIR/$name"

  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    echo "已經裝好了 /$name"
  elif [[ -e "$dest" || -L "$dest" ]]; then
    echo "跳過 /$name：$dest 已經有別的東西了，不會覆蓋它" >&2
  else
    ln -s "$src" "$dest"
    echo "已安裝 /$name"
  fi
done
