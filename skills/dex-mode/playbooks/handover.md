# Playbook: handover

For a pause, a handover or a request to save a stopping point. For a return to earlier work, use **recall**.

1. On a pause, start no new work. Stop your workers safely and clean up only processes you started. Preserve edits and evidence. A pause alone gives no permission to commit, push, discard changes or contact anyone.
2. Check the current branch, commit, working tree and relevant evidence. Distinguish committed work, local edits and plans. Mark missing or stale results as unverified.
3. Write a short note in chat by default. Include the goal, repository, branch (or detached HEAD) and commit, decisions, last verified step with its check and evidence location, outstanding changes, blockers and first safe action on return. Use relative paths. Leave out secrets, personal data and private context.
4. Save a file only when requested. Use a fresh dated file such as `context/inbox/YYYY-MM-DD topic handover.md`. Project notes are shared. Include only project facts, strip sensitive details and warn the user if you found any. Never copy personal notes into a project. For private work or dextack itself use `DEXTACK_HOME/context/inbox/` and confirm the file is ignored and untracked before writing. If the destination is unsafe, keep the note in chat. Read back any saved note and report its path.
