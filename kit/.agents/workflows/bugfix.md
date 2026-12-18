---
name: bugfix
description: Reproduce a bug with a failing test, find the root cause, fix it and get the fix reviewed.
argument-hint: <ticket id or bug description>
---
# Workflow: bugfix

Input: a ticket id or a bug description, ideally with the steps to reproduce, the expected
behaviour and the actual behaviour.
To run a role, follow the "Roles" convention in `.agents/README.md`.

## 0. Set up
Same as in `feature.md`, but `status.md` has these steps:
`- [ ] reproduce`, `- [ ] root-cause`, `- [ ] fix`, `- [ ] review`.

## 1. Reproduce (role: tester, bug-fix mode)
Write the smallest test that fails because of the bug, then run it and confirm that it fails.
If you can't reproduce the bug, **stop**. Tell the user what you tried and what you need from them.

## 2. Root cause (role: planner)
Write `plan.md`. Its **Approach** section names the root cause with `path:line` and explains why
the bug happens, not only where. List other places where the same mistake could occur.

## 3. Fix (role: implementer)
Make the smallest fix for the root cause. The reproducing test must now pass, and so must
`.agents/check.sh`.

## 4. Review (role: reviewer)
The same loop as step 5 of `feature.md`, with at most 2 fix rounds.

## 5. Finish
Report the root cause in one sentence, the fix, the reproducing test, and any similar places
from step 2 that still need a look. Don't commit or push unless the user asks.
