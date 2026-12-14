# Codex

- Skills: linked into `~/.agents/skills/` by `sync.ps1` (Codex's user-level skills folder). Invoke by name ("use dex-mode") or from the skills picker.
- Rules: `sync.ps1` writes AGENTS.md (plus any guardrail layers) into a managed block in `~/.codex/AGENTS.md`. Projects use their own `AGENTS.md`.
- Mapping: "subagent" = Codex sub-agents or a separate task if available, else inline; "ask the user" = ask in plain text; "todo list" = Codex's plan feature, else a checklist in the reply.
- Effort levels: set the model and reasoning effort in Codex's model settings. Light = low effort; Standard = your default; Deep = the strongest model at high effort.
- Hard limits: guardrails are instructions. To block commands or network access outright, use Codex's approval and sandbox settings as well.
