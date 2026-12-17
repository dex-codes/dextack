---
name: reflect
description: After a task, capture what was learned as a concrete edit to the user's stack (AGENTS.md principles, a dex-mode playbook, or a new skill) in the dextack repo. Use for "reflect", "save that lesson", "remember to do it this way", or when the same correction has come up twice.
---

# reflect

Turn a lesson from this session into a change to the stack, so the next run does it right without being told.

DEXTACK_HOME is the path given at the top of the global rules (AGENTS.md). Edit the files there, not the copies in tool folders.

1. Name the lesson in one sentence: what went wrong or took too long, and what would have avoided it.
2. Pick the smallest, most enforceable place to put it, in this order:
   - a script, test or check the agent can run (best: it can't be ignored)
   - a step in the relevant playbook in `skills/dex-mode/playbooks/`
   - a new playbook, if this is a new kind of task that will recur
   - a principle in `AGENTS.md` (only if it applies to almost every task)
3. For a skill or playbook, follow `../dex-mode/playbooks/author-skill.md` from the first trial through verification. Keep the edit short. If an existing line already covers it, sharpen that line instead of adding a new one.
4. Show the user the change as a diff with a one-line reason.
5. If you added or removed a skill folder, or changed AGENTS.md, run the sync now:
   `dextack sync` (or, if that isn't found, `powershell -ExecutionPolicy Bypass -File "<DEXTACK_HOME>\sync.ps1"`).
   Let the tool ask the user for permission as normal. If you can't run commands, give them that exact line to paste.
   Skip this for edits inside an existing skill or playbook: those are live already.
6. Offer to commit the change with a one-line message. Never push unless the user asks.
