---
name: recall
description: Rebuild the user's current working context on a topic (or overall) from project and personal context notes, saved threads and git history, and hand back a short current-state brief. Use for "recall", "catch me up", "where did I leave off", "what am I working on", or before resuming work.
---

# recall

Rebuild where things stand, then hand back a short brief. Read only what the topic needs.

## Sources (in this order)

DEXTACK_HOME is the path given at the top of the global rules (AGENTS.md).

1. **The current project**, if there is one (set up by `dextack init`):
   - `context/now.md`: where the project stands.
   - `context/inbox/`: saved threads about the project. Newest first (by file name or date), only those matching the topic.
   - Its `AGENTS.md`, `git log` for the last 7 days, open branches, uncommitted changes, and open PRs if a GitHub CLI is available and signed in.
2. **The user's personal context**, for anything across projects or not tied to one:
   - `DEXTACK_HOME/context/now.md`: overall priorities, people, deadlines.
   - `DEXTACK_HOME/context/inbox/`: personal saved threads.
3. Any other repo the user names (use its `context/` folder too, if it has one).

If the project has no `context/` folder, suggest `dextack init`.

## Steps

1. Pin the scope: topic (or "everything") and time window (default: last 7 days). State it in one line.
2. Read the sources above. If the tool supports subagents and there's a lot to read, give each source to one subagent and keep only their summaries.
3. Check live state for anything you mention: a branch really exists, a PR is really open, a change is really uncommitted.
4. Write the brief.

## Brief format

- **Where things stand:** at most 5 bullets.
- **Threads:** one line each, starting with one tag: `[done]`, `[in progress]`, `[waiting on someone]`, `[blocked]`, `[not started]`.
- **Problems:** at most 5 recurring ones, including anything tried that didn't work.
- **Next move:** the single most useful next action.

Keep it to one screen. Never copy anything from the user's personal context (DEXTACK_HOME/context) into a project, commit or message.

If you found something important that `context/now.md` in the project doesn't reflect (a decision, a new blocker), offer to update it.
