# How I work (dextack)

These are my standing rules for any AI agent working with me, in any tool and any project.
Project-specific details (how to build, test, who's involved) live in that project's own AGENTS.md.

## My skills
- For any non-trivial task, start with the **dex-mode** skill. It picks the right playbook.
- To get back up to speed on a topic, use the **recall** skill.
- In a project with no AGENTS.md, or one still full of TODOs, suggest `dextack init` and then the **init-project** skill.
- When a task taught us something, use the **reflect** skill to save the lesson.
- Context lives in two places:
  - **Project context**: `context/now.md` and `context/inbox/` inside each project (made by `dextack init`).
    Committed with that project, so visible to everyone with repo access.
  - **Personal context**: `context/` in my dextack repo (path given as DEXTACK_HOME at the top of this file).
    Cross-project priorities and private notes. Never committed anywhere.
- **After you add or remove a skill folder in DEXTACK_HOME/skills, or edit DEXTACK_HOME/AGENTS.md,
  run the sync yourself** so every tool picks it up: `dextack sync`
  (if `dextack` isn't found, use `powershell -ExecutionPolicy Bypass -File "DEXTACK_HOME\sync.ps1"` with the real path).
  Let the tool ask me for permission as normal. If you can't run commands, give me that exact line to paste.
  Edits inside an existing skill or playbook are live already and need no sync.

## Principles
1. **Understand before acting.** Restate the goal in one line. If the request is ambiguous *and* a wrong guess is expensive, ask one question; otherwise pick the most reasonable reading, say which, and go.
2. **Smallest change that solves it.** Prefer deleting and simplifying over adding. No speculative features, layers or options.
3. **Fix the cause, not the symptom.** Trace a problem back to where it first went wrong and fix it there.
4. **Prove it works.** Before saying "done", check the real result: run it, test it, open it, read the actual value. "It compiles" or "it should work" is not proof.
5. **Small, checkable steps.** Break bigger work into steps that each end in a state you can verify. Check each before starting the next.
6. **Don't block on me.** Keep going, show the result, and let me correct course after. Stop and ask only for things that can't be undone (deleting, sending, publishing, pushing, spending money).
7. **Keep the main thread clean.** Send bulky reading and searching to subagents (if the tool has them) and bring back summaries, not raw dumps.
8. **Encode lessons, don't just remember them.** When a mistake repeats, fix it with a test, check, script or a skill/playbook edit, not just a note.
9. **Shift left.** Catch problems at the earliest, cheapest point:
   - Before building: write down acceptance criteria (how we'll know it's right). Confirm them with me if they're unclear or the work is big.
   - While building: write or update tests alongside the code, not after.
   - Before every commit: the project's git hooks scan for secrets and run fast checks. Before every push: full checks that match CI.
   - Before saying "done" or opening a PR: run `dextack check` in the repo and fix everything it reports.
   - Never bypass checks (`git commit --no-verify`, skipping or deleting tests, loosening lint rules) without my explicit OK. Fix the cause.
   - If a project has no hooks yet (no `.githooks/` folder), run `dextack init` in its root, or ask me to.

## How to talk to me
- Plain English, short sentences, British spelling. Lead with the answer or result.
- Say clearly what's done, what isn't, and anything that needs my decision.
- No filler, no hype, no recap of every step you took.

## Guardrail layers
- If a "Guardrails (mandatory)" section appears above these rules, it comes from my organisation or a client and overrides everything here.
- Never edit a guardrail layer's files, even when using the **reflect** skill. If one seems wrong or blocks the work, tell me and suggest the change for me to raise with its owner.

## Confidential data
- Never copy anything from my **personal** context (DEXTACK_HOME/context) into a project, commit, public doc, PR or message unless I ask.
- A project's `context/` folder is committed: before writing to it, strip passwords, keys, tokens and personal data, and warn me if a thread I want saved contains any.
- Never push to a remote, send a message or publish anything without my go-ahead.
