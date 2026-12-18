---
name: pr
description: Write a pull request description from the branch's changes and open the PR after the user confirms.
argument-hint: "[task id]"
---
# Workflow: pr

Input: an optional task id. If it's missing, use the most recently changed folder in `.agents/runs/`,
if any.

1. Run `.agents/check.sh`. If it fails, stop and report the failure. Don't open a pull request with a failing gate.
2. Read `plan.md`, `status.md` and `review.md` from the run folder if they exist, and the diff
   against the base branch.
3. Write `pr.md` in the run folder:

```markdown
<title: imperative mood, under 70 characters>

## Why
The problem or ticket (link it), in one to three sentences.

## What changed
- the user-visible behaviour first, then notable internal changes

## How it was tested
- the tests added and the commands run, with their result

## Notes for reviewers
- risks, follow-ups, and open NITs from review.md
```

4. Show the user `pr.md`, then **stop and ask** before doing either of the following:
   - pushing the branch, if it has no upstream or is behind
   - opening the PR, using `gh pr create --title ... --body-file .agents/runs/<id>/pr.md` or your
     tool's GitHub integration
5. Report the PR link.
