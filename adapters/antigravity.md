# Antigravity

- Skills: linked into `~/.gemini/config/skills/` by `sync.ps1`. That folder works for the Antigravity app, IDE and CLI. Type `/dex-mode` etc. to invoke.
- Rules: `sync.ps1` writes AGENTS.md (plus any guardrail layers) into a managed block in `~/.gemini/AGENTS.md` (global rules for all workspaces). Gemini CLI reads that file too. Antigravity-only rules can go in `~/.gemini/GEMINI.md`, which takes priority in Antigravity.
- Rule files over about 24 KB get cut off, which could drop guardrails. `dextack sync` warns you when the combined rules get close.
- Mapping: "subagent" = Antigravity's parallel agents if available, else inline; "ask the user" = ask in chat; "todo list" = its task list or plan.
- Effort levels: choose the model in the model picker. Light = a fast model; Standard = your default; Deep = the strongest model with planning turned on.
- Hard limits: guardrails are instructions. To block terminal commands outright, use Antigravity's terminal and review policies as well.
