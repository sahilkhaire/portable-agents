#!/usr/bin/env bash
# Installs the agent kit into a project.
#
# Usage: ./install.sh [project-dir] [--force]
#   project-dir  defaults to the current directory
#   --force      replace an existing .agents/ folder's kit files (your mcp.json and
#                check.local.sh are kept)
set -euo pipefail

KIT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/kit"
DEST="."
FORCE=0
for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    -h | --help) sed -n '2,8p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "install: unknown option: $arg" >&2; exit 2 ;;
    *) DEST="$arg" ;;
  esac
done

[ -d "$KIT/.agents" ] || { echo "install: kit not found at $KIT" >&2; exit 1; }
[ -d "$DEST" ] || { echo "install: no such directory: $DEST" >&2; exit 1; }
DEST="$(cd "$DEST" && pwd)"
[ "$DEST" != "$(dirname "$KIT")" ] || { echo "install: choose a project directory, not the kit itself" >&2; exit 1; }

if [ -d "$DEST/.agents/roles" ] && [ "$FORCE" = 0 ]; then
  echo "install: $DEST/.agents already exists. Re-run with --force to update the kit files." >&2
  exit 1
fi

mkdir -p "$DEST/.agents"
for item in README.md check.sh sync.sh mcp.example.json roles workflows; do
  rm -rf "${DEST:?}/.agents/$item"
  cp -R "$KIT/.agents/$item" "$DEST/.agents/$item"
done
chmod +x "$DEST/.agents/check.sh" "$DEST/.agents/sync.sh"
echo "installed .agents/"

if [ -e "$DEST/AGENTS.md" ]; then
  echo "kept      AGENTS.md (already exists; compare with $KIT/AGENTS.md)"
else
  cp "$KIT/AGENTS.md" "$DEST/AGENTS.md"
  echo "installed AGENTS.md (fill in the TODOs)"
fi

if ! grep -qsxF '.agents/runs/' "$DEST/.gitignore"; then
  if [ -s "$DEST/.gitignore" ] && [ -n "$(tail -c1 "$DEST/.gitignore")" ]; then echo >>"$DEST/.gitignore"; fi
  echo '.agents/runs/' >>"$DEST/.gitignore"
  echo "updated   .gitignore"
fi

echo
"$DEST/.agents/sync.sh"

cat <<'EOF'

Next:
  1. Fill in the TODOs in AGENTS.md.
  2. Run .agents/check.sh. If your stack isn't detected, add .agents/check.local.sh.
  3. Optional: cp .agents/mcp.example.json .agents/mcp.json, edit it, then run .agents/sync.sh.
  4. Commit .agents/, AGENTS.md and the generated files.
  5. In your agent, run /feature <ticket>, or say "follow .agents/workflows/feature.md".
EOF
