---
name: feature
description: Plan, implement, test and review a feature end to end, pausing for human approval of the plan.
argument-hint: <ticket id or feature description>
---
# Workflow: feature

Input: a ticket id or a feature description.
To run a role, follow the "Roles" convention in `.agents/README.md`.

## 0. Set up
- Task id: the ticket id if one was given, otherwise a short kebab-case slug of the description.
- Create `.agents/runs/<task-id>/` and a `status.md` with these lines:
  `- [ ] plan`, `- [ ] approve`, `- [ ] implement`, `- [ ] test`, `- [ ] review`.
- If the run folder already exists, read `status.md` and resume from the first unchecked step.

## 1. Plan (role: planner)
Produces `plan.md`.

## 2. Approve (human)
Show the user a summary of `plan.md` in five lines or fewer, and list any **BLOCKING** questions.
**Stop and wait for approval.** If the user changes the plan, update `plan.md`, then continue.

## 3. Implement (role: implementer)
Done when `.agents/check.sh` passes.

## 4. Test (role: tester)
Done when the new tests pass and `.agents/check.sh` passes.

## 5. Review (role: reviewer)
Produces `review.md`.
- `APPROVE`: go to step 6.
- `CHANGES_REQUESTED`: run implementer and then tester again with `review.md` as input, and
  review again. Allow at most **2** fix rounds. After that, stop and hand the remaining findings
  to the user.

## 6. Finish
Report the following:
- what changed, in three lines or fewer
- the tests added
- the final review verdict, and any NITs left open
- the next step: `/pr <task-id>`, or "follow `.agents/workflows/pr.md`"

Don't commit or push unless the user asks.
