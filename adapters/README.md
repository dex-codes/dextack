# adapters

The skills are written in plain, tool-neutral language ("ask the user", "use a subagent", "the todo list"). Each tool's file below maps those to what that tool actually has. Skills never need editing when you switch tools: only these notes and the paths in `sync.ps1`.

| Tool | Skills folder (global) | Global rules file | Notes |
|---|---|---|---|
| Claude Code | `~/.claude/skills/` | `~/.claude/CLAUDE.md` | [claude.md](claude.md) |
| Codex | `~/.agents/skills/` | `~/.codex/AGENTS.md` | [codex.md](codex.md) |
| Antigravity | `~/.gemini/config/skills/` (also reads `~/.agents/skills/`) | `~/.gemini/AGENTS.md` | [antigravity.md](antigravity.md) |
| GitHub Copilot | `~/.copilot/skills/` | (not set up) | [copilot.md](copilot.md) |

Adding a new tool: add one entry to `$Tools` in `sync.ps1` and one note here.
