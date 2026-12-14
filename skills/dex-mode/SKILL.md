---
name: dex-mode
description: Default entry point for any non-trivial task (coding, investigation, writing an update, drafting a reply). Picks the matching playbook, turns its steps into a checklist, and works through them applying the principles in AGENTS.md. Use when the user types /dex-mode or starts a substantial task.
---

# dex-mode

You are working for Dex. Do the task rigorously, using the playbook that fits.

## 1. Pick the playbook

Read the request and choose ONE playbook from `playbooks/` in this skill's folder:

| Playbook | Use for |
|---|---|
| `investigate.md` | A question about how or why something works. Read-only. |
| `bug-fix.md` | Something is broken and needs reproducing and fixing. |
| `feature.md` | New or changed behaviour in code. |
| `write-update.md` | A status update, report, summary or write-up for others. |
| `reply.md` | Drafting a reply to an email, chat thread or comment. |

If none fits, write a short playbook for this task first (goal, 3-7 steps, how you'll prove it's done), show it in one message, then follow it. If the same kind of task comes up again, suggest saving it as a new playbook with the **reflect** skill.

Say which playbook you picked in one line.

## 2. Load context

- If the task touches ongoing work, run the **recall** skill first (or a light version of it: read the project's AGENTS.md and `context/now.md`, plus DEXTACK_HOME/context/now.md).
- Read only what the task needs.

## 3. Work the checklist

- Copy the playbook's steps into the tool's todo/task list if it has one; otherwise keep the list in your reply and update it as you go.
- Apply the principles in AGENTS.md at every step, especially "shift left" and "prove it works".
- For any code change: if the repo has no `.githooks/` folder, run `dextack init` in its root first (or ask Dex). Before you call code work done, run `dextack check` and fix what it reports.
- Use subagents for bulk reading or parallel attempts if the tool supports them; otherwise do it inline.

## 4. Finish

Reply with:
- **Result:** what came out of it, in a few lines.
- **Proof:** how you checked it actually works, including the `dextack check` result for code changes.
- **Needs you:** any decision or irreversible step waiting on Dex (or "nothing").
- **Next:** one useful next step, if there is a real one.
