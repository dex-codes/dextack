---
name: init-project
description: Fill in a project's AGENTS.md (created by `dextack init`) by reading the codebase, replacing every TODO with verified facts about this project. Use for "init project", "fill in AGENTS.md", "set this repo up for agents", or after running `dextack init`.
---

# init-project

Make this project's `AGENTS.md` accurate and useful to any AI agent. It describes the **project**, not Dex: his personal rules are already loaded globally from dextack, so never copy them in here.

1. If there is no `AGENTS.md` in the project root, ask Dex to run `dextack init` first (or run it yourself if you can run commands; the tool will ask his permission).
2. Read the project: README, package/build files, CI config, folder structure, a few representative source files, and `git log --oneline -20`.
3. Replace every `TODO` with facts you found. For each command (install, build, run, test, lint), **run it if it's safe and quick** to confirm it works, and write down the exact working form. If a command doesn't apply, delete the line. If you can't confirm something, write it with "(unverified)".
4. Layout: one short line per top-level folder saying what lives there.
5. Conventions: only what the code and history actually show (naming, test locations, branch and commit style). Don't invent rules.
6. "Don't": anything risky you spotted, such as generated files, migrations, production config or secrets.
7. Keep the whole file under about 80 lines: it's loaded on every turn. Remove the "Created by dextack init" comment when done.
8. If `context/now.md` is still the blank template, fill in what you can confirm from the repo (goal, what's in progress from open branches and recent commits) and leave the rest for Dex.
9. Show Dex the result in one message with anything you couldn't verify listed first. Don't commit unless he asks.
