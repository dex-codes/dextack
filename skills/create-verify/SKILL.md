---
name: create-verify
description: Create or maintain a project's verification skill and feature map. Use for "create verify", "audit the verify skill", stale verification steps or when a project can't check behaviour beyond unit tests.
---

# create-verify

Look for the skill named in the project's AGENTS.md or under `.agents/skills/verify-*/`. If it exists, go to Maintenance. If an audit finds no skill, report the gap and offer creation. For a new skill start at Creation. Use isolated local data. Keep secrets and personal data out of evidence. Respect all approval rules.

## Maintenance
1. Resolve ambiguous targets with the user. Read the existing skill and locate its feature map. If the user only reports a failure, audit it. Edit steps when asked to fix or maintain them.
2. Compare the feature index with its files, current entry points and recent changes. Flag missing journeys. Check the expected outcome against requirements before changing a test.
3. Follow the skill's launch and doctor steps. Drive every mapped journey on the real user surface, recording the build, action, expected and actual result and evidence path. After a surprise, check health again before continuing. Clean up after success or failure and confirm the evidence survives.
4. Distinguish stale instructions, broken helpers and product regressions. For an audit only, report findings. For maintenance, fix proven errors only inside the verification skill and rerun affected journeys. Report product defects separately. Never weaken an expectation to pass.
5. Report each journey as passed, failed or blocked. For blocked checks give the missing prerequisite and what you tried. Summarise coverage gaps and repairs. Claim full coverage of the map only when every journey ran.

## Creation

### 1. Learn the project from the code
Ask the user only what you can't observe.
- **Surface:** what a user actually touches: web UI, API, CLI or terminal UI, desktop, mobile, library. Pick the main one and note the others.
- **Run:** the project's own start command (package scripts, Makefile, README, AGENTS.md), plus ports, environment variables, seed data and sign-in.
- **Drive:** how an agent can use it from a script. Use existing end-to-end tests or harnesses first. Otherwise: browser automation for web apps, plain HTTP calls for services, a pseudo-terminal or tmux session for CLIs.
- **Evidence:** screenshots, terminal output, response bodies, logs, exit codes, database rows.
- **Isolation:** whether a second copy can run beside the user's own (other port, temporary data folder). If not, the skill must refuse to drive an instance it didn't start.

If the project doesn't build or start as it is, fix that first or report exactly what's broken. Don't write a skill against a broken base.

Prefer tools the project already has. Adding a new dependency (such as a browser automation library) needs the user's OK: say what and why. Add it as a dev dependency of the project; never install anything globally.

### 2. Write the skill
Create `.agents/skills/verify-<app>/SKILL.md` (`<app>` is a short project name) with frontmatter `name: verify-<app>` and a description naming the app, the surface and when to use it. Fill every section from what you found, with no placeholders:
- **Launch:** the exact command to start a fresh instance from an empty data folder (including migrations and seed data), how to tell it's ready to use (not merely that a process answers), and how to stop it.
- **Doctor:** one read-only check: is the instance up, the right build, on our port, signed in?
- **Drive:** real commands, URLs, selectors or prompts from this project. Prefer stable handles (labels, test ids, routes) over screen positions.
- **Evidence:** what to capture and where (`.verify-evidence/`, git-ignored). Use the real user path, not test-only shortcuts. Capture the action and the resulting state. Check side effects (files, rows, messages) as well as what's on screen. Mock only at real external boundaries. If a "dry run" mode is used, check what it really skips.
- **Cleanup:** stop only what this run started, by process id or container name, never by process name. Never delete the evidence.
- **Helpers:** any script the skill ships lives in its folder, runs exactly as shown, and is referenced from the skill.

### 3. Seed the feature map
Create `features/README.md` (an index) and one file per main user-facing feature (start with 3-5). Each covers: what it is, how a user reaches it, how to drive it, the observable end state that proves it works, and gotchas. If the seed data can't support a journey, the journey reports a failure and the reason goes under gotchas. Never weaken a journey to make it pass.

### 4. Prove it
Follow the new skill end to end once: launch, doctor, drive one feature, capture evidence, clean up, then confirm the evidence still exists. Fix and repeat until it works, cleaning up after every failed attempt. A verify skill that was never run is a draft, not a deliverable.

### 5. Wire it in
- In the project's AGENTS.md, under "Checks", add: "To prove behaviour, follow `.agents/skills/verify-<app>/SKILL.md`." Every tool reads AGENTS.md, so this works whichever tool opens the project.
- Add `.verify-evidence/` to the project's `.gitignore`.
- If one end-to-end smoke check runs in under about a minute, offer to add it to `.githooks/pre-push.checks`.
- Tell the user what was proven and what wasn't (for example, features not yet mapped).
