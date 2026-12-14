---
name: correct
description: Make a mistake that keeps happening in a project impossible to repeat. Fixes it at the highest level that works (design, then types, then a check the git hooks run, then a test, with written rules last) and proves the new check catches the real mistake. Use for "correct", "agents keep doing X", "stop this happening again", or when the same correction is needed twice.
---

# correct

The user keeps correcting agents for the same mistake. Change the project so the next agent can't make it.

Assume the next agent sees only the files it opened, copies the nearest example and takes the shortest path that works. Make the right way the easy way.

If the mistake is about how the user wants agents to work everywhere, not in this project, use the **reflect** skill instead.

## 1. Find the mistake classes
- Start from what the user said. Then look for more of the same: recent commits and reverts, review comments, fixes that undo agent work, workaround comments, and `context/enforced-rules.md` if it exists.
- Group them into classes. A class counts once it has happened twice. Show each class with its evidence (commit, file:line, or the user's correction).

## 2. Fix each class at the highest level that works
1. **Design it away.** One owner per piece of state, one supported way per task. Hide internals so the wrong import fails. Replace hand-synced lists with one source of truth. Delete old ways and dead code an agent would copy.
2. **Types.** Make the bad state impossible to write.
3. **A check the hooks run.** A lint rule, script or search added to `.githooks/pre-commit.checks` (fast) or `.githooks/pre-push.checks` (slow), whose error message names the right way to do it. If the bad pattern is already common, fail only on new occurrences.
4. **A test** of the behaviour that broke.
5. **A written rule, last,** in the project's AGENTS.md, only for judgement calls nothing can check.

If the project has no `.githooks/` folder, run `dextack init` in its root first (or ask the user).

## 3. Prove each fix
- Show the new check failing on the real past mistake (recreate it on a scratch branch or in a temporary file), then passing on the fixed code. Paste both outputs.
- Run `dextack check` to show nothing else broke.
- One commit per class. Don't push without the user's go-ahead.
- An exception to a check goes on the offending line with a reason and the user's approval.

## 4. Keep the rule table
Keep `context/enforced-rules.md` in the project:

| Rule | Enforced by | Added | Evidence |
|---|---|---|---|

If the user corrects you again for a rule already in the table, its enforcement failed: fix it at a higher level in the same change. Remove a row once the mistake can't happen any more (for example, the old API was deleted).

## Reply
Each class with its evidence, the level you chose and why a higher level didn't work, and the two proof outputs.
