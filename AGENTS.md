# AGENTS.md

This repository is the portable-agents kit itself. What gets installed into user projects lives in `kit/`.

## Layout
- `kit/AGENTS.md`: the template copied into projects. This is not the file for this repo.
- `kit/.agents/`: the roles, workflows, `sync.sh` and `check.sh` that get installed.
- `install.sh`: copies the kit into a project.
- `tests/run.sh`: end-to-end tests. They install into temporary projects and assert on the results.

## Commands
- Test: `./tests/run.sh`. It must pass before any change is done.
- Lint: `shellcheck --severity=warning install.sh kit/.agents/*.sh tests/run.sh`

## Rules
- Shell must run on bash 3.2 with BSD tools (macOS). See CONTRIBUTING.md for the list of
  features to avoid.
- Roles and workflows in `kit/` must stay tool-neutral. Tool-specific output belongs only in the
  `gen_*` functions of `sync.sh`.
- Every behaviour change needs a test in `tests/run.sh`.
- `sync.sh` must never overwrite or delete a file it didn't create.
