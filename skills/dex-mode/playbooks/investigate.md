# Playbook: investigate

For "how does X work", "why is Y like this", "are we sure about Z". Read-only: change nothing.

1. Write the question as one precise sentence. Note what a good answer must include.
2. Find the entry points (files, functions, docs, configs) and read outward from there.
3. For "why" questions, check the history too: commit messages, PR discussions, linked tickets.
4. Separate what you **verified** (read it, ran it) from what you **inferred**. Label inferences.
5. Where a claim can be checked by running something cheap and read-only, run it.
6. Answer: the direct answer first, then the evidence (file and line, commit, output), then open questions.
