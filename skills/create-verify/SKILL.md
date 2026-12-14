---
name: create-verify
description: Give a project a scripted, repeatable way for any agent to prove the app really works by launching it, using it the way a user does, capturing evidence and cleaning up. Writes a project skill at .agents/skills/verify-<app>/ with a feature map, and proves it by running it once. Use for "create verify", "how do we prove this works", or when a project can't check behaviour beyond unit tests.
---

# create-verify

Write a project skill that the next agent, starting cold in the middle of a task, can follow to drive the real app and prove behaviour. Run it yourself before handing it over.

## 1. Learn the project from the code
Ask the user only what you can't observe.
- **Surface:** what a user actually touches: web UI, API, CLI or terminal UI, desktop, mobile, library. Pick the main one and note the others.
- **Run:** the project's own start command (package scripts, Makefile, README, AGENTS.md), plus ports, environment variables, seed data and sign-in.
- **Drive:** how an agent can use it from a script. Use existing end-to-end tests or harnesses first. Otherwise: browser automation for web apps, plain HTTP calls for services, a pseudo-terminal or tmux session for CLIs.
- **Evidence:** screenshots, terminal output, response bodies, logs, exit codes, database rows.
- **Isolation:** whether a second copy can run beside the user's own (other port, temporary data folder). If not, the skill must refuse to drive an instance it didn't start.

If the project doesn't build or start as it is, fix that first or report exactly what's broken. Don't write a skill against a broken base.

Prefer tools the project already has. Adding a new dependency (such as a browser automation library) needs the user's OK: say what and why. Add it as a dev dependency of the project; never install anything globally.

## 2. Write the skill
Create `.agents/skills/verify-<app>/SKILL.md` (`<app>` is a short project name) with frontmatter `name: verify-<app>` and a description naming the app, the surface and when to use it. Fill every section from what you found, with no placeholders:
- **Launch:** the exact command to start a fresh instance from an empty data folder (including migrations and seed data), how to tell it's ready to use (not merely that a process answers), and how to stop it.
- **Doctor:** one read-only check: is the instance up, the right build, on our port, signed in?
- **Drive:** real commands, URLs, selectors or prompts from this project. Prefer stable handles (labels, test ids, routes) over screen positions.
- **Evidence:** what to capture and where (`.verify-evidence/`, git-ignored). Use the real user path, not test-only shortcuts. Capture the action and the resulting state. Check side effects (files, rows, messages) as well as what's on screen. Mock only at real external boundaries. If a "dry run" mode is used, check what it really skips.
- **Cleanup:** stop only what this run started, by process id or container name, never by process name. Never delete the evidence.
- **Helpers:** any script the skill ships lives in its folder, runs exactly as shown, and is referenced from the skill.

## 3. Seed the feature map
Create `features/README.md` (an index) and one file per main user-facing feature (start with 3-5). Each covers: what it is, how a user reaches it, how to drive it, the observable end state that proves it works, and gotchas. If the seed data can't support a journey, the journey reports a failure and the reason goes under gotchas. Never weaken a journey to make it pass.

## 4. Prove it
Follow the new skill end to end once: launch, doctor, drive one feature, capture evidence, clean up, then confirm the evidence still exists. Fix and repeat until it works, cleaning up after every failed attempt. A verify skill that was never run is a draft, not a deliverable.

## 5. Wire it in
- In the project's AGENTS.md, under "Checks", add: "To prove behaviour, follow `.agents/skills/verify-<app>/SKILL.md`." Every tool reads AGENTS.md, so this works whichever tool opens the project.
- Add `.verify-evidence/` to the project's `.gitignore`.
- If one end-to-end smoke check runs in under about a minute, offer to add it to `.githooks/pre-push.checks`.
- Tell the user what was proven and what wasn't (for example, features not yet mapped).
