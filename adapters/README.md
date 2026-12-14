# adapters

Skills and rules are written in tool-neutral words ("ask the user", "use a subagent if the tool supports them", "the todo list") and never name an AI model. Each tool's note below maps those words, and the Light / Standard / Deep effort levels, to what that tool actually has. Switching tools means updating these notes and the paths in `sync.ps1`, never the skills. `tools/lint-stack.sh` fails if a skill uses a tool-specific name or a model name.

| Tool | Global skills | Project skills | Global rules file | Notes |
|---|---|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` | `~/.claude/CLAUDE.md` | [claude.md](claude.md) |
| Codex | `~/.agents/skills/` | `.agents/skills/` | `~/.codex/AGENTS.md` | [codex.md](codex.md) |
| Antigravity | `~/.gemini/config/skills/` (also reads `~/.agents/skills/`) | `.agents/skills/` | `~/.gemini/AGENTS.md` | [antigravity.md](antigravity.md) |
| GitHub Copilot | `~/.copilot/skills/` | `.github/skills/` | (not set up) | [copilot.md](copilot.md) |

Project-specific skills that dextack creates (such as `verify-<app>` from **create-verify**) go in `.agents/skills/` and are named in the project's AGENTS.md, which every tool reads. That way they work in any tool, whether or not it scans that folder itself.

## Effort levels

The global rules define three levels. Which model and settings each one uses is your choice per tool, kept here so it's in one place and easy to update when models change.

| Level | Meaning | Typical setting |
|---|---|---|
| Light | Mechanical work | The tool's fastest or cheapest model, low reasoning effort |
| Standard | Default | The tool's default model and effort |
| Deep | High-risk work, or when asked | The tool's strongest model at its highest reasoning effort; parallel agents if supported (max 3) |

Fill in each tool's note with the exact choice you want, if you want to pin one.

## Capabilities skills may use (with fallbacks)

| Capability | If the tool lacks it |
|---|---|
| Subagents / parallel agents | Do the work inline, one pass at a time |
| A todo or task list | Keep a checklist in the reply and update it |
| A structured "ask the user" prompt | Ask in plain text |
| Running commands | Give the user the exact command to paste |

Adding a new tool: add one entry to `$Tools` in `sync.ps1` and one note here.
