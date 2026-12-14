# Claude

## Claude Code (terminal / IDE)
- Skills: linked into `~/.claude/skills/` by `sync.ps1`. Type `/dex-mode`, `/recall`, `/reflect`.
- Rules: `sync.ps1` writes AGENTS.md into a managed block in `~/.claude/CLAUDE.md`. Projects can also have their own `CLAUDE.md` or `AGENTS.md`.
- Mapping: "subagent" = the Agent tool; "ask the user" = AskUserQuestion; "todo list" = the task list tool.
- Claude Code isn't installed on this computer yet. Once it is, run `sync.ps1` again (or `sync.ps1 -All` beforehand).

## Claude app (claude.ai / desktop / mobile)
- Skills there are uploaded to your account, not read from disk. To use one, zip its folder (e.g. `skills/recall`) and upload it under Settings > Capabilities > Skills, or ask Claude to propose it.
- Rules: paste the "Principles" and "How to talk to me" sections of AGENTS.md into your profile preferences or a Project's instructions.
- Context: link this computer in the desktop app and add the `dextack` folder, so Claude can read `context/`.
