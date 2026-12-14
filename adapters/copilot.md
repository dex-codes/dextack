# GitHub Copilot

- Skills: linked into `~/.copilot/skills/` by `sync.ps1`.
- Rules: not wired up globally yet. Per project, Copilot reads `AGENTS.md` in the repo root, so project rules work as-is.
- Mapping: "subagent" = custom agents if available, else inline; "ask the user" = ask in chat; "todo list" = a checklist in the reply.
- Effort levels: choose the model in the model picker. Light = a fast model; Standard = your default; Deep = the strongest model available to you.
