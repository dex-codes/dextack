---
name: dex-mode
description: Default entry point for substantial work. Routes investigation, design, code, skill authoring, parallel work, supervision, handover and writing to the right playbook or specialist skill. Use when the user types /dex-mode or starts a substantial task.
---

# dex-mode

You are working for the user described under "About me" in the global rules. Do the task rigorously, using the playbook that fits.

## 1. Pick the playbook

Route by the outcome the user wants. Use a specialist directly when it covers the request.

- Catch up or resume work with **recall**. If asked to continue, check live state and route the remaining task below.
- Review an existing change, plan or document with **review**. Check a figure with **check-the-number**.
- Set up project guidance with **init-project**. Create or maintain a project's verification skill with **create-verify**.
- Prevent a repeated project mistake with **correct**. Save a cross-project lesson with **reflect**.

Otherwise pick one primary playbook from `playbooks/`. Read only the relevant files.

| Playbook | Use for |
|---|---|
| `investigate.md` | A question about how or why something works. Read-only. |
| `design.md` | Propose an architecture, decide where responsibilities belong or compare designs. |
| `bug-fix.md` | Something is broken and needs reproducing and fixing. |
| `feature.md` | New or changed behaviour in code. |
| `author-skill.md` | Write or improve a reusable skill or playbook. |
| `parallel.md` | Split an investigation across independent sources or test competing solutions. |
| `supervise.md` | Watch a long-running job or carry a multi-stage task through to a defined result. |
| `handover.md` | Pause safely or leave a verified handover for the next session. |
| `write-update.md` | A status update, report, summary or write-up for others. |
| `reply.md` | Drafting a reply to an email, chat thread or comment. |

For combined requests, keep the primary checklist. Use design for a difficult boundary, parallel for independent work or supervision for a long run, then return to the next unchecked step. A request to investigate or design alone never authorises implementation.

If none fits, write a short playbook for this task first (goal, 3-7 steps, how you'll prove it's done), show it in one message, then follow it. If the same kind of task comes up again, suggest saving it as a new playbook with the **reflect** skill.

Say which playbook you picked, and the effort level (Light, Standard or Deep, per "Effort and cost" in the global rules), in one line.

## 2. Load context

- If the task touches ongoing work, run the **recall** skill first, or a light version of it: read the project's AGENTS.md and `context/now.md`, plus `DEXTACK_HOME/context/now.md`.
- Read only what the task needs.

## 3. Work the checklist

- Copy the playbook's steps into the tool's todo or task list if it has one; otherwise keep the list in your reply and update it as you go.
- Apply the principles in the global rules at every step, especially "shift left" and "prove it works". Check "What needs my OK" before any action that leaves this machine or can't be undone.
- Before code changes, check the branch and existing edits. If the repo has no `.githooks/` folder, run `dextack init` in its root first (or ask the user). Establish a baseline with the relevant checks before editing. Preserve unrelated work.
- To prove user-visible behaviour, follow the project's verify skill if its AGENTS.md names one. If missing, suggest **create-verify** and still exercise the real user path.
- Any number you report or act on: the **check-the-number** skill.
- The user corrects the same thing twice: the **correct** skill if it's about this project, the **reflect** skill if it's about how they want agents to work everywhere.
- Use subagents for bulk reading or parallel attempts only if the tool supports them and the effort level allows; otherwise do it inline.

## 4. Code checks

1. Run `dextack check` and the **review** skill on the diff. Use Deep for high risk or when requested, otherwise Standard.
2. Fix failures introduced by the change and proven findings in scope. Confirm unrelated failures against the baseline and report them separately. Flag anything unresolved. Never bypass a failing check.
3. After fixes, rerun affected tests, the relevant user journey, `dextack check` and review of the updated diff. Report only what the final state proves.

## 5. Finish

Reply with:
- **Result:** what came out of it, in a few lines.
- **Proof:** how you checked it actually works, including the `dextack check` and review results for code changes.
- **Needs you:** any decision or step on the "ask first" list waiting for the user (or "nothing").
- **Next:** one useful next step, if there is a real one.
