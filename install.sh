#!/usr/bin/env bash
# Install the rustudio-dev-skill folder into your agent's skills directory.
#
# This script only COPIES files from this checkout. It does not download anything,
# does not use sudo, and does not touch any path outside the skills folders below.
#
# Usage:
#   ./install.sh                 install for Antigravity (agy)      -> ~/.gemini/antigravity/skills
#   ./install.sh --target claude install for Claude Code            -> ~/.claude/skills
#   ./install.sh --target agents install for generic agents         -> ~/.agents/skills
#   ./install.sh --target all    install for all three
#   ./install.sh --dir PATH      install into PATH/rustudio-dev-skill
#   ./install.sh --dry-run       show what would happen, change nothing
#   ./install.sh --uninstall     remove the installed copy (use with --target / --dir)
#   ./install.sh --help
set -eu

NAME="rustudio-dev-skill"
SRC="$(cd "$(dirname "$0")" && pwd)"
FILES="SKILL.md metadata.json LICENSE references"

target="agy"
custom_dir=""
dry=0
uninstall=0

usage() { sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --target)    [ $# -ge 2 ] || { echo "--target needs a value" >&2; exit 2; }; target="$2"; shift 2 ;;
    --dir)       [ $# -ge 2 ] || { echo "--dir needs a value" >&2; exit 2; }; custom_dir="$2"; shift 2 ;;
    --dry-run)   dry=1; shift ;;
    --uninstall) uninstall=1; shift ;;
    -h|--help)   usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "${HOME:-}" ] && [ -z "$custom_dir" ]; then
  echo "HOME is not set; pass --dir PATH." >&2
  exit 1
fi

dirs=""
if [ -n "$custom_dir" ]; then
  dirs="$custom_dir"
else
  case "$target" in
    agy|antigravity) dirs="$HOME/.gemini/antigravity/skills" ;;
    claude)          dirs="$HOME/.claude/skills" ;;
    agents)          dirs="$HOME/.agents/skills" ;;
    all)             dirs="$HOME/.gemini/antigravity/skills
$HOME/.claude/skills
$HOME/.agents/skills" ;;
    *) echo "Unknown target: $target (use agy, claude, agents, all)" >&2; exit 2 ;;
  esac
fi

run() {
  if [ "$dry" -eq 1 ]; then echo "[dry-run] $*"; else "$@"; fi
}

if [ "$uninstall" -eq 0 ]; then
  for f in $FILES; do
    [ -e "$SRC/$f" ] || { echo "Missing $SRC/$f. Run this script from a full checkout." >&2; exit 1; }
  done
fi

echo "$dirs" | while IFS= read -r base; do
  [ -n "$base" ] || continue
  dest="$base/$NAME"
  if [ "$uninstall" -eq 1 ]; then
    if [ -d "$dest" ]; then
      # Safety: only delete a folder that looks like this skill.
      if [ -f "$dest/SKILL.md" ] && grep -q "^name: $NAME\$" "$dest/SKILL.md"; then
        run rm -rf "$dest"
        echo "Removed $dest"
      else
        echo "Refusing to delete $dest: it does not look like $NAME." >&2
      fi
    else
      echo "Not installed at $dest"
    fi
    continue
  fi
  run mkdir -p "$dest"
  # Replace old reference files so removed docs do not linger.
  run rm -rf "$dest/references"
  for f in $FILES; do
    run cp -R "$SRC/$f" "$dest/"
  done
  echo "Installed to $dest"
done

if [ "$uninstall" -eq 0 ] && [ "$dry" -eq 0 ]; then
  echo
  echo "Done. Start a NEW chat in your agent so it picks up the skill."
fi
