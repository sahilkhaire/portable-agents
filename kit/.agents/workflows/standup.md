---
name: standup
description: Summarise your work since the last working day from git and open pull requests, ready to paste into standup.
argument-hint: "[since, e.g. yesterday or 2026-01-05]"
---
# Workflow: standup

Input: an optional start date. By default, start from the previous working day: Friday if today
is Monday, otherwise yesterday.

1. Author: `git config user.email`. Use it only to filter. Don't print it.
2. Commits: `git log --all --author=<email> --since=<date> --pretty='%h %s'`, grouped by branch.
3. If `gh` is installed and authenticated, also fetch:
   - `gh pr list --author @me --state all --search "updated:>=<date>"`
   - `gh pr list --search "review-requested:@me" --state open`
4. Read `status.md` from any run folders changed since that date, to find unfinished steps.
5. Print the following in chat and write nothing to disk:

```
Yesterday: <done items, one line each, with PR or ticket ids>
Today:     <unfinished steps and open PRs that need you>
Blockers:  <BLOCKING questions from plan.md or review.md, or "none">
```

Don't post the summary anywhere. The user pastes it themselves.
