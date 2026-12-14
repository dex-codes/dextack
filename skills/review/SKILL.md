---
name: review
description: Proof-only review of a change, branch, PR, plan or document. Reviewers try to break it, and a finding is kept only when a run (or, for a document, a source) proves it. Also names the one fact the change is safe because of. Use for "review", "review this PR/branch/diff", "try to break this", "check this doc", and before opening a PR.
---

# review

Try to break the work. Keep only findings you can prove. Report them; don't fix anything unless the user asks.

## 1. Frame
- **Scope:** what the user named. Otherwise the current branch's changes against its base branch, including uncommitted changes. For a document: the file or text given.
- **Intent:** in 1-2 lines, what the work is meant to do, from the user's words, commit messages, the PR description, acceptance criteria, or the document's purpose. If you can't tell, ask.
- **Risk:** High if it touches sign-in or permissions, secrets, payments, personal data, data deletion or migrations, concurrency, public APIs, or anything hard to undo. Otherwise Normal.

## 2. Effort level (see "Effort and cost" in the global rules)
- **Standard (default):** review it yourself in three separate passes, one lens each: (a) correctness and edge cases, (b) security and data safety, (c) does it really meet the intent. Write each pass's findings down before starting the next.
- **Deep:** only when the user asks for a thorough review or the risk is High. If the tool supports subagents, run up to 3 independent reviewers in parallel, one lens each (on different models if the tool lets you choose). Give each only the scope, the intent and the brief below, never your own opinions. Without subagents, do the Standard passes and add a fourth: "what would an attacker or a careless caller do?"
- Say which level you're using and why, in one line.

## 3. Brief for code, plans and designs
> Break this change. Prove each problem with a run against the real code: a failing test, a script that shows the wrong behaviour, or command output. Keep scratch files outside the repo or on a throwaway branch. Report each finding as: title, the exact command, what it printed, and what the intent requires instead. Leave out anything you didn't run: style, naming, and risks that need some future change to matter. No findings is a valid result.

For a plan with no code yet, prove findings with a small prototype or by running checks against the current code.

## 4. Brief for documents (updates, reports, emails, proposals)
> Check this document against its sources. A finding needs evidence: a source that contradicts a claim (file, data, link, saved thread), arithmetic that doesn't add up, a commitment the author may not be able to make (dates, money, promises), or something the reader needs for the stated purpose that is missing. Quote the exact sentence and the evidence. Leave out style preferences unless they change the meaning.

Run the **check-the-number** skill on every figure the document depends on.

## 5. Verify
- Rerun each finding's command yourself (or re-check its source). Keep it only if the failure shows and it breaks the intent.
- Merge findings with the same root cause.
- A problem that existed before this change doesn't block it: list it under "Pre-existing".

## 6. Safe-because fact
Most changes that look risky are safe because of one fact, e.g. "the only callers are X and Y, and both were updated". Find it and push it as far down this list as is cheap:
1. Asserted. 2. Pointed at a real file:line. 3. Walked the failure path and showed it can't be reached. 4. Proved with a script or test that calls the real code. 5. Reproduced in the running app (use the project's verify skill if AGENTS.md names one).

## Report
- **Intent** and **Level** (with the reason).
- **Findings:** each with what breaks, the proof (command and output, or quote and source), severity (blocks / should fix / minor) and a one-line suggested fix. Or "No proven findings".
- **Safe because:** the fact, and how far it was proved (1-5), or "unproven".
- **Pre-existing:** problems this change didn't cause.
- **Dropped:** how many unproven findings were dropped, and the main reasons, in one line.
