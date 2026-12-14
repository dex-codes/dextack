# dextack

My personal AI working stack: principles, playbooks and skills that work the same in Claude, Codex, Antigravity, Copilot or whatever comes next. Inspired by [pstack](https://github.com/cursor/plugins/tree/main/pstack).

Built on two open standards, so nothing here is tied to one vendor:
- **AGENTS.md**: always-on rules.
- **Agent Skills (SKILL.md)**: on-demand skills.

## Layout

```
AGENTS.md          principles + how I work (copied into every tool's global rules)
skills/
  dex-mode/        entry point: picks a playbook and works through it
    playbooks/     investigate, bug-fix, feature, write-update, reply
  recall/          rebuild my current context on a topic
  reflect/         turn a lesson into an edit to this stack
  init-project/    fill in a project's AGENTS.md after `dextack init`
context/           my notes (now.md, inbox/); stays on this computer, never committed
adapters/          per-tool notes: paths and name mappings
bin/               the `dextack` command (cmd, PowerShell, Git Bash)
tools/             the command's code
sync.ps1           links everything into each installed tool
```

## Setup (once per computer)

```powershell
cd "C:\AG Projects\dextack"
powershell -ExecutionPolicy Bypass -File .\sync.ps1
```

Preview first without changing anything: add `-WhatIf`. Set up tools you haven't installed yet: add `-All`.
The first run also adds the `dextack` command to your PATH. Open a new terminal afterwards.

## The dextack command

| Command | What it does |
|---|---|
| `dextack init` | Run inside any project. Creates `AGENTS.md` (with build/test commands it can detect), a `CLAUDE.md` pointing at it, and `context/now.md` + `context/inbox/` for that project. All are committed with the project's own git. Never overwrites existing files. Then run `/init-project` in your AI tool to fill in the rest. |

**Two kinds of context:** each project's `context/` is committed with that project and shared with anyone who has repo access. The `context/` folder in this repo is your private, cross-project notes and is never committed.
| `dextack check` | Runs all of the current repo's checks now: secret scan over every tracked file, fast checks, full checks. Use before a PR. |
| `dextack sync` | Same as running `sync.ps1`. Accepts `-WhatIf` and `-All`. |
| `dextack layer add <folder> [name]` | Adds a folder of organisation or client guardrails. Then syncs. |
| `dextack layer list` | Shows your guardrail layers, in priority order, and what each contains. |
| `dextack layer remove <name>` | Removes a layer. Then syncs. |
| `dextack where` | Prints where dextack lives. |

## Shift left (on by default)

Problems get caught at the earliest, cheapest step:

| When | What happens | Enforced by |
|---|---|---|
| Before building | Agent writes acceptance criteria, confirms if unclear | `AGENTS.md` principle 9, feature/bug-fix playbooks |
| While building | Tests written alongside the code (bugs start as a failing test) | Playbooks |
| Every commit | Secret scan + fast checks (lint, type check); commit blocked on failure | Git hook from `dextack init` |
| Every push | Full checks (build, tests) matching CI; push blocked on failure | Git hook from `dextack init` |
| Before "done" / PR | `dextack check` across the whole repo | Playbooks, project `AGENTS.md` |

`dextack init` puts the hooks in the project's `.githooks/` folder (committed, so the team shares them) and turns them on with `git config core.hooksPath .githooks`. The commands they run are in `.githooks/pre-commit.checks` and `.githooks/pre-push.checks`: one per line, filled in from what `init` detects, then checked against CI by `/init-project`.

- **Teammates:** after cloning, run `git config core.hooksPath .githooks` once (or `dextack init` if they use dextack).
- **Secret scan:** uses [gitleaks](https://github.com/gitleaks/gitleaks) if installed, otherwise a built-in scan for keys, tokens, private keys, passwords and files like `.env` or `*.pem`. A false positive can be marked by adding `dextack:allow` to that line.
- **Existing hooks:** if a repo already uses Husky or its own hooks, `init` leaves them alone and tells you how to call dextack's checks from them.
- **Bypassing:** `git commit --no-verify` skips the hooks. Agents are told never to do this without your explicit OK.

## Guardrail layers

A guardrail layer is any folder of rules (and optionally skills) that must sit **on top of** your own stack, for example your company's AI policy or a client's rules. Layers you add are written at the top of every tool's global rules, marked as mandatory, and take priority over your personal rules, project files and chat requests. The first layer you add has the highest priority.

What dextack reads from a layer folder:

| In the folder | Used as |
|---|---|
| `AGENTS.md` and/or `GUARDRAILS.md` | Rules |
| `rules/*.md` (also `.mdc`, `.txt`) | Rules, in name order |
| neither of the above | every top-level `.md` / `.txt` except `README.md` |
| `skills/<name>/SKILL.md` | Skills, linked like your own (a layer's skill wins on a name clash) |

PDFs and Word files can't be loaded as rules: convert the parts that matter to Markdown.

Your layer paths are saved in `layers.json`, which stays on this computer (see `layers.example.json`). On a new computer, add them again. If a layer folder is a git repo your organisation maintains, `git pull` it and run `dextack sync` to pick up rule changes; changes to its skills are live straight away.

Guardrails are instructions to the agent. Hard limits (blocking commands, denying file access) need each tool's own permission settings; see `adapters/`.
| `dextack help` | Lists the commands. |

## When to run sync.ps1 again

| You did this | Run sync? |
|---|---|
| Edited an existing skill or playbook | No, it's live |
| Started a new project | No |
| Added or removed a skill folder | Yes |
| Edited AGENTS.md | Yes |
| A guardrail layer's rules changed | Yes |
| New computer or newly installed tool | Yes |

## Daily use

1. Keep `context/now.md` current (2 minutes a day). Save important threads into `context/inbox/`.
2. Start real tasks with `/dex-mode`. Start the day or resume work with `/recall`.
3. When something goes wrong twice, run `/reflect` and commit the change.
