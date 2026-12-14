# Codex

- Skills: linked into `~/.agents/skills/` by `sync.ps1` (Codex's user-level skills folder). Invoke by name, e.g. "use dex-mode", or `$dex-mode` / the skills picker.
- Rules: `sync.ps1` writes AGENTS.md into a managed block in `~/.codex/AGENTS.md`. Projects use their own `AGENTS.md`.
- Mapping: "subagent" = Codex sub-agents or a separate task if available, else do it inline; "ask the user" = ask in plain text; "todo list" = Codex's plan/todo feature, else a checklist in the reply.
