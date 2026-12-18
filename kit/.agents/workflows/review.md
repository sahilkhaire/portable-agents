---
name: review
description: Review the current branch's changes for bugs, security issues and broken project rules.
argument-hint: "[base branch, default main]"
---
# Workflow: review

Input: an optional base branch. Default to `main`, or `master` if `main` doesn't exist.

1. Task id: `review-<current branch name>`. Create `.agents/runs/<task-id>/`.
2. Collect the diff: `git diff <base>...HEAD` plus any uncommitted changes from `git diff HEAD`.
   If the diff is empty, say so and stop.
3. Run `.agents/check.sh` and note whether it passes.
4. Run the reviewer role on the diff. It writes `review.md`.
5. Show the user the verdict, the gate result, and the findings ranked by severity.
   Don't fix anything unless the user asks.
