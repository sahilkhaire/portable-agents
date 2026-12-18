#!/usr/bin/env bash
# The quality gate. Agents run this before they say a step is done, and it must exit 0.
#
# Order of precedence:
#   1. .agents/check.local.sh, if present and executable: your project's own gate
#   2. `make check`, if the Makefile defines a check target
#   3. Detected stacks: Go, Node (npm/pnpm/yarn), Python, Rust
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if [ -x .agents/check.local.sh ]; then exec .agents/check.local.sh "$@"; fi
if [ -f Makefile ] && grep -qE '^check:' Makefile; then exec make check; fi

ran=0
step() { printf '\n==> %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

if [ -f go.mod ]; then
  ran=1
  step "gofmt"
  unformatted="$(find . -name '*.go' -not -path './vendor/*' -print0 | xargs -0 gofmt -l)"
  if [ -n "$unformatted" ]; then echo "needs gofmt:"; echo "$unformatted"; exit 1; fi
  step "go vet ./..."; go vet ./...
  if have golangci-lint; then step "golangci-lint run"; golangci-lint run; fi
  step "go test -race ./..."; go test -race ./...
fi

if [ -f package.json ]; then
  ran=1
  pm=npm
  if [ -f pnpm-lock.yaml ]; then pm=pnpm; elif [ -f yarn.lock ]; then pm=yarn; fi
  has_script() { node -e 'const s=require("./package.json").scripts||{};process.exit(s[process.argv[1]]?0:1)' "$1"; }
  for s in lint typecheck test; do
    if has_script "$s"; then step "$pm run $s"; "$pm" run "$s"; fi
  done
fi

if [ -f pyproject.toml ] || [ -f setup.py ] || [ -f requirements.txt ]; then
  ran=1
  if have ruff; then step "ruff check"; ruff check .; fi
  if have mypy && { [ -f mypy.ini ] || grep -qs '^\[tool.mypy\]' pyproject.toml; }; then step "mypy"; mypy .; fi
  if have pytest; then step "pytest"; pytest -q; fi
fi

if [ -f Cargo.toml ]; then
  ran=1
  step "cargo fmt --check"; cargo fmt --check
  step "cargo clippy"; cargo clippy --all-targets -- -D warnings
  step "cargo test"; cargo test
fi

if [ "$ran" = 0 ]; then
  echo "check: no known stack found. Create an executable .agents/check.local.sh" >&2
  echo "       that runs your lint and tests." >&2
  exit 1
fi
printf '\ncheck: passed\n'
