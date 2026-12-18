# AGENTS.md

Rules for AI coding agents working in this repository. Keep this file short and specific:
every line should change what an agent does. Replace each `TODO` below with your project's details.

## Project
- What it is: TODO, one sentence
- Stack: TODO (language, framework, database)
- Layout: TODO, the main folders and what each holds

## Commands
- Quality gate: `.agents/check.sh`. Run it before calling any change done. It must exit 0.
- Run locally: TODO
- Single test: TODO, for example `go test ./pkg/foo -run TestBar`

## Conventions
- TODO: error handling style
- TODO: naming, file layout, where new code goes
- TODO: patterns to copy (point at real files) and patterns to avoid

## Boundaries
- Never commit secrets or print them. Read them from environment variables.
- Don't log personal data (emails, phone numbers, payment details).
- Ask before you push, open a pull request, change a ticket, run a migration, or send anything
  outside this machine.
- Don't edit generated files, which are listed in `.agents/.generated`. Edit `.agents/` and run `.agents/sync.sh`.

## Workflows
Playbooks live in `.agents/workflows/`: `feature`, `bugfix`, `review`, `pr` and `standup`.
When asked to run one, follow its file step by step. See `.agents/README.md` for the conventions
they share.
