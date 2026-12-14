# Claude

## Claude Code (terminal / IDE)
- Skills: linked into `~/.claude/skills/` by `sync.ps1`. Type `/dex-mode`, `/recall`, `/review` and so on.
- Rules: `sync.ps1` writes AGENTS.md (plus any guardrail layers) into a managed block in `~/.claude/CLAUDE.md`. `dextack init` gives each project a `CLAUDE.md` that imports its `AGENTS.md`.
- Mapping: "subagent" = the Agent tool; "ask the user" = its question prompt; "todo list" = its task list.
- Effort levels: pick the model and effort with the model picker. Light = a faster model; Standard = your default; Deep = the strongest model at its highest effort, with subagents for parallel work.
- Hard limits: guardrails are instructions. To block commands or paths outright, use Claude Code's permission settings (deny rules) as well.
- Not installed on this computer yet. Once it is, run `dextack sync`.

## Claude app (claude.ai / desktop / mobile)
- Skills there are uploaded to your account, not read from disk. To use one, zip its folder (e.g. `skills/review`) and upload it in the skills settings, or ask Claude to propose it.
- Rules: paste the "About me", "Principles" and "What needs my OK" sections of AGENTS.md into your preferences or a Project's instructions.
- Context: link this computer in the desktop app and add the `dextack` folder, so Claude can read `context/`.
