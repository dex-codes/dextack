# Antigravity

- Skills: linked into `~/.gemini/config/skills/` by `sync.ps1`. That folder works for the Antigravity app, IDE and CLI. Type `/dex-mode` etc. to invoke.
- Rules: `sync.ps1` writes AGENTS.md into a managed block in `~/.gemini/AGENTS.md` (global rules for all workspaces). Gemini CLI reads that file too. If you also keep Antigravity-only rules, put them in `~/.gemini/GEMINI.md`, which takes priority in Antigravity.
- Rule files over ~24 KB get truncated, so keep AGENTS.md short.
- Mapping: "subagent" = Antigravity's parallel agents (Agent Manager) if available, else inline; "ask the user" = ask in chat; "todo list" = the task list / plan artifact.
