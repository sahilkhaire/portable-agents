#!/usr/bin/env bash
# End-to-end tests for install.sh, sync.sh and check.sh. Needs bash 3.2+, jq and git.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
pass=0
fail=0

ok() { pass=$((pass + 1)); echo "ok   $1"; }
no() { fail=$((fail + 1)); echo "FAIL $1"; }
t() { # t <name> <command...>
  name="$1"; shift
  if "$@" >"$WORK/out" 2>&1; then ok "$name"; else no "$name"; sed 's/^/     /' "$WORK/out"; fi
}
not() { ! "$@"; }

new_project() { # new_project <name>: an empty Go project
  P="$WORK/$1"
  mkdir -p "$P"
  printf 'module example.com/x\n\ngo 1.22\n' >"$P/go.mod"
  printf 'package x\n\nfunc Add(a, b int) int { return a + b }\n' >"$P/x.go"
}

# --- install ---
new_project basic
t "install succeeds" "$REPO/install.sh" "$P"
t "AGENTS.md installed" test -f "$P/AGENTS.md"
t "runs/ ignored" grep -qxF '.agents/runs/' "$P/.gitignore"
t "claude subagent generated" test -f "$P/.claude/agents/reviewer.md"
t "read-only role restricts tools" grep -qx 'tools: Read, Grep, Glob, Bash' "$P/.claude/agents/reviewer.md"
t "read-write role keeps all tools" not grep -q '^tools:' "$P/.claude/agents/implementer.md"
t "claude command generated" grep -q 'workflows/feature.md' "$P/.claude/commands/feature.md"
t "cursor command generated" test -f "$P/.cursor/commands/feature.md"
t "copilot prompt generated" test -f "$P/.github/prompts/feature.prompt.md"
t "gemini command generated" grep -q '{{args}}' "$P/.gemini/commands/feature.toml"
t "CLAUDE.md imports AGENTS.md" grep -qx '@AGENTS.md' "$P/CLAUDE.md"
t "fresh install is in sync" "$P/.agents/sync.sh" --check
t "second install refused without --force" not "$REPO/install.sh" "$P"
t "install --force works" "$REPO/install.sh" "$P" --force

# --- drift detection ---
echo "extra" >>"$P/.agents/roles/reviewer.md"
t "--check fails after a source edit" not "$P/.agents/sync.sh" --check
"$P/.agents/sync.sh" >/dev/null
t "sync fixes drift" "$P/.agents/sync.sh" --check
echo "hand edit" >>"$P/.claude/commands/pr.md"
t "--check fails after a generated file is hand-edited" not "$P/.agents/sync.sh" --check
"$P/.agents/sync.sh" >/dev/null

# --- stale cleanup ---
rm "$P/.agents/workflows/standup.md"
t "--check reports removed workflow" not "$P/.agents/sync.sh" --check
"$P/.agents/sync.sh" >/dev/null
t "stale claude command removed" not test -e "$P/.claude/commands/standup.md"
t "stale gemini command removed" not test -e "$P/.gemini/commands/standup.toml"
t "manifest no longer lists it" not grep -q standup "$P/.agents/.generated"

# --- single target keeps the others ---
"$P/.agents/sync.sh" claude >/dev/null
t "syncing one target keeps other targets' files" test -f "$P/.cursor/commands/feature.md"
t "syncing one target keeps manifest entries" grep -qxF .cursor/commands/feature.md "$P/.agents/.generated"

# --- user files are never overwritten ---
new_project existing
printf '# My rules\n' >"$P/CLAUDE.md"
printf '# Mine\n' >"$P/AGENTS.md"
"$REPO/install.sh" "$P" >"$WORK/install.log" 2>&1
t "existing CLAUDE.md kept" grep -qx '# My rules' "$P/CLAUDE.md"
t "existing AGENTS.md kept" grep -qx '# Mine' "$P/AGENTS.md"
t "skip is reported" grep -q "skip CLAUDE.md" "$WORK/install.log"
t "unmanaged file not in manifest" not grep -qxF CLAUDE.md "$P/.agents/.generated"
"$P/.agents/sync.sh" --force >/dev/null 2>&1
t "--force takes over the file" grep -qx '@AGENTS.md' "$P/CLAUDE.md"

# --- MCP translation ---
new_project mcp
"$REPO/install.sh" "$P" >/dev/null
cp "$P/.agents/mcp.example.json" "$P/.agents/mcp.json"
"$P/.agents/sync.sh" >/dev/null
t "claude: stdio env kept as \${VAR}" jq -e '.mcpServers.github.env.GITHUB_PERSONAL_ACCESS_TOKEN == "${GITHUB_TOKEN}"' "$P/.mcp.json"
t "claude: remote gets type http" jq -e '.mcpServers["remote-example"].type == "http"' "$P/.mcp.json"
t "cursor: env becomes \${env:VAR}" jq -e '.mcpServers.github.env.GITHUB_PERSONAL_ACCESS_TOKEN == "${env:GITHUB_TOKEN}"' "$P/.cursor/mcp.json"
t "cursor: header env translated" jq -e '.mcpServers["remote-example"].headers.Authorization == "Bearer ${env:EXAMPLE_API_TOKEN}"' "$P/.cursor/mcp.json"
t "gemini: url becomes httpUrl" jq -e '.mcpServers["remote-example"].httpUrl and (.mcpServers["remote-example"].url | not)' "$P/.gemini/settings.json"
jq '.theme = "Dracula"' "$P/.gemini/settings.json" >"$WORK/s" && cp "$WORK/s" "$P/.gemini/settings.json"
"$P/.agents/sync.sh" >/dev/null
t "gemini: other settings kept on re-sync" jq -e '.theme == "Dracula"' "$P/.gemini/settings.json"

# --- quality gate ---
new_project gate
"$REPO/install.sh" "$P" >/dev/null
if command -v go >/dev/null 2>&1; then
  t "gate passes on clean Go project" "$P/.agents/check.sh"
  printf 'package x\nfunc  Bad( ) {}\n' >"$P/bad.go"
  t "gate fails on unformatted Go" not "$P/.agents/check.sh"
  rm "$P/bad.go"
else
  echo "skip go gate tests (go not installed)"
fi
printf '#!/usr/bin/env bash\nexit 3\n' >"$P/.agents/check.local.sh"
chmod +x "$P/.agents/check.local.sh"
t "check.local.sh takes precedence" not "$P/.agents/check.sh"
mkdir -p "$WORK/empty"
"$REPO/install.sh" "$WORK/empty" >/dev/null
t "gate fails when no stack detected" not "$WORK/empty/.agents/check.sh"

echo
echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
