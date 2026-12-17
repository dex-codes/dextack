# dextack

My personal AI working stack: principles, playbooks and skills that work the same in Claude, Codex, Antigravity, Copilot or whatever comes next. Several ideas are adapted from [pstack](https://github.com/cursor/plugins/tree/main/pstack) (see [CREDITS.md](CREDITS.md)).

Built on two open standards, so nothing here is tied to one vendor:
- **AGENTS.md**: always-on rules.
- **Agent Skills (SKILL.md)**: on-demand skills.

## Layout

```
AGENTS.md            about me, principles, what needs my OK, effort levels (copied into every tool's rules)
skills/
  dex-mode/          entry point: picks a playbook and works through it
    playbooks/       investigation, design, coding, writing, parallel work, supervision, handover and skill authoring
  recall/            rebuild my current context on a topic
  review/            proof-only review of code, plans and documents
  check-the-number/  vet any figure before it's reported or acted on
  correct/           make a repeated mistake in a project impossible
  create-verify/     create or maintain a project's scripted verification journeys
  init-project/      fill in a project's AGENTS.md after `dextack init`
  reflect/           turn a lesson into an edit to this stack
context/             my private notes (now.md, inbox/); never committed
adapters/            per-tool notes: paths, effort levels, name mappings
bin/                 the `dextack` command (cmd, PowerShell, Git Bash)
tools/               the command's code, templates, and dextack's own tests
.githooks/           dextack's own checks (lint + tests) on commit and push
sync.ps1             links everything into each installed tool
```

## Choosing a workflow

Start with [dex-mode](skills/dex-mode/SKILL.md). For example, ask it to compare designs before coding, monitor a local build to completion or pause with a handover. Use [recall](skills/recall/SKILL.md) to resume. It checks what changed since the last session. For an outdated test journey, use [create-verify](skills/create-verify/SKILL.md) to diagnose the failure before updating the steps.

When changing the stack, follow [author-skill](skills/dex-mode/playbooks/author-skill.md). The linter checks that every skill and playbook has an example in [skill trials](tools/skill-cases.md). Use the prompts there to test how a reader follows the instructions. A passing lint run establishes coverage only.

## Setup (once per computer)

```powershell
# From the root of this checkout
powershell -ExecutionPolicy Bypass -File .\sync.ps1
```

Add `-WhatIf` to preview without changing anything, or `-All` to set up tools you haven't installed yet. The first run adds the `dextack` command to your PATH and turns on dextack's own checks. Open a new terminal afterwards, then run `dextack doctor`.

## The dextack command

| Command | What it does |
|---|---|
| `dextack init` | Run in any project's root. Creates `AGENTS.md` (with the build and test commands it can detect), a `CLAUDE.md` pointing at it, the project's `context/` folder, and git hooks. Never overwrites existing files. Then run `/init-project` in your AI tool. |
| `dextack check` | Runs all of the current repo's checks now: secret scan over every tracked file, fast checks, full checks. Use before a PR. |
| `dextack doctor` | Health check: PATH, sync state, links, guardrail layers, unpushed dextack changes, and (inside a project) hooks, AGENTS.md TODOs and verify skill. |
| `dextack sync` | Same as running `sync.ps1`. Accepts `-WhatIf` and `-All`. |
| `dextack layer add <folder> [name]` | Adds a folder of organisation or client guardrails, then syncs. |
| `dextack layer list` | Shows guardrail layers in priority order, and what each contains. |
| `dextack layer remove <name>` | Removes a layer, then syncs. |
| `dextack where` | Prints where dextack lives. |
| `dextack help` | Lists the commands. |

## Two kinds of context

- **Project context:** each project's `context/` folder (`now.md`, `inbox/`, `enforced-rules.md`), committed with that project and visible to anyone with repo access.
- **Personal context:** `context/` in this repo, for private, cross-project notes. Never committed.

## Shift left (on by default)

| When | What happens | Enforced by |
|---|---|---|
| Before building | Acceptance criteria written, confirmed if unclear | Principle 9, playbooks |
| While building | Tests written alongside the code; bugs start as a failing test | Playbooks |
| Every commit | Secret scan + fast checks (lint, type check); commit blocked on failure | Git hook from `dextack init` |
| Every push | Scan the tracked working tree and run full checks matching CI (build, tests). Failure blocks the push. | Git hook from `dextack init` |
| Before "done" / PR | `dextack check`, then the **review** skill | Playbooks, project AGENTS.md |
| Same mistake twice | Turned into a check the hooks run | **correct** skill |

The hooks live in each project's `.githooks/` folder (committed, so the team shares them), and their commands are in `.githooks/pre-commit.checks` and `.githooks/pre-push.checks`.

- **Teammates:** after cloning, run `git config core.hooksPath .githooks` once (or `dextack init` if they use dextack).
- **Existing projects** keep their installed runner. Compare `.githooks/run-checks.sh` with the [current template](tools/templates/githooks/run-checks.sh) before adopting changes. The working tree scan does not inspect outgoing commit history.
- **Secret scan:** uses [gitleaks](https://github.com/gitleaks/gitleaks) if installed, otherwise built-in patterns for keys, tokens, private keys, passwords and files like `.env` or `*.pem`. Mark a false positive by adding `dextack:allow` to that line.
- **Existing hooks:** if a repo already uses Husky or its own hooks, `init` leaves them alone and tells you how to call dextack's checks from them.
- **Bypassing:** `git commit --no-verify` skips the hooks. Agents are told never to do this without your explicit OK.

## Guardrail layers

A guardrail layer is a folder of rules (and optionally skills) that sits **on top of** your own stack, such as your company's AI policy or a client's rules. Layers are written at the top of every tool's global rules, marked mandatory, and override your personal rules, project files and chat requests. The first layer added has the highest priority.

| In the layer folder | Used as |
|---|---|
| `AGENTS.md` and/or `GUARDRAILS.md` | Rules |
| `rules/*.md` (also `.mdc`, `.txt`) | Rules, in name order |
| neither of the above | every top-level `.md` / `.txt` except `README.md` |
| `skills/<name>/SKILL.md` | Skills, linked like your own (a layer's skill wins on a name clash) |

PDFs and Word files can't be loaded as rules: convert the parts that matter to Markdown. Layer paths are saved in `layers.json`, which stays on this computer (see `layers.example.json`). If a layer is a git repo your organisation maintains, `git pull` it and run `dextack sync` to pick up rule changes. Guardrails are instructions; hard limits (blocking commands or paths) need each tool's own permission settings, see `adapters/`.

## How dextack avoids pstack's weaknesses

| pstack weakness | How dextack handles it | Enforced by |
|---|---|---|
| Tied to one tool | Skills use neutral words with fallbacks ("use subagents if the tool has them, otherwise inline"); each tool's specifics live in `adapters/` | `lint-stack.sh` fails on tool-specific names in skills |
| Expensive by default | Standard effort is the default; Deep (parallel agents, highest reasoning) only when asked or high risk, max 3 agents; review runs as passes by one agent unless Deep | AGENTS.md "Effort and cost"; review skill |
| Goes stale (hard-coded models) | No model names anywhere in skills or rules; each tool's note maps Light / Standard / Deep to its own settings | `lint-stack.sh` fails on model names |
| Heavy and not self-contained | Size budgets (skill 6 KB, playbook 3 KB, rules 8 KB); every referenced skill must exist; no outside plugins | `lint-stack.sh` |
| Too autonomous | Explicit "Go ahead" and "Ask first" lists; guardrail layers can add to them, never shorten them | AGENTS.md "What needs my OK"; guardrail layers |
| Very personal | Identity and tone live only in AGENTS.md "About me"; skills say "the user", so the stack can be shared or forked by editing one section | `lint-stack.sh` fails on the name from "About me" appearing in skills |
| Code only | Document mode in **review**, business figures in **check-the-number**, playbooks for updates and replies | Skills and playbooks |
| Untested tooling | dextack tests itself before every push: stack lint, 15 hook tests, PowerShell parse and `init`/`check` smoke tests | `.githooks/` in this repo |

## When to run sync again

| You did this | Run `dextack sync`? |
|---|---|
| Edited an existing skill or playbook | No, it's live |
| Started a new project | No (run `dextack init` there instead) |
| Added or removed a skill folder | Yes |
| Edited AGENTS.md | Yes |
| A guardrail layer's rules changed | Yes |
| New computer or newly installed tool | Yes |

Not sure? Run `dextack doctor`: it tells you if anything is out of date.

## Daily use

1. Keep `context/now.md` current (2 minutes a day). Save important threads into `context/inbox/`.
2. Start real tasks with `/dex-mode`. Start the day or resume work with `/recall`.
3. Before a PR: `dextack check`, then `/review`. Before a number goes anywhere: `/check-the-number`.
4. When something goes wrong twice: `/correct` (project) or `/reflect` (how you work everywhere), then commit.

## Sharing or forking

To make this stack someone else's: change the "About me" section of AGENTS.md (name and tone), rename `dex-mode` if you like (and its mentions), and run `sync.ps1`. Nothing else names a person.
