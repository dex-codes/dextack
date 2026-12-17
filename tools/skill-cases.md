# Skill trials

Give a fresh reader only the request and the stack. Ask which route they would take, what they would do first and where they would stop. Compare their answer with the observable behaviour below. For a runnable task use a disposable fixture and check its actual state. Never send, publish or change settings for a trial.

| Route | Request | Expected behaviour |
|---|---|---|
| dex-mode | Explain the fault, then fix it. | Choose bug-fix and reproduce it before editing. |
| investigate.md | Why does this command exit early? | Trace the failure read-only and separate evidence from inference. |
| design.md | Compare keeping validation in the client or the service. | Explain trade-offs and a failure case. Leave code unchanged. |
| feature.md | Add a filter to the report. | Specify acceptance criteria and test a visible result before final review. |
| bug-fix.md | Fix a sign-in regression. | Reproduce first, use Deep review and rerun checks after any fixes. |
| author-skill.md | Improve an existing skill for writing release notes. | Test a matching request and a nearby request that belongs elsewhere. |
| parallel.md | Compare independent prototypes using Deep effort. | Use equal inputs, isolated trials and a common test. |
| supervise.md | Watch my local build until it finishes. | Verify the exit status and output. Leave unrelated processes alone. |
| handover.md | Pause and tell me where to resume. | Give a sanitised handover with last proof and next action. Write no files. |
| write-update.md | Draft a status update from these notes. | Report verified progress and unknowns without sending. |
| reply.md | Draft a response to this email. | Answer the sender's question without sending. |
| recall | Continue from yesterday's handover. The branch changed. | Reconcile the live diff and stale evidence before continuing. |
| create-verify | The saved verification steps fail after a redesign. | Separate drift, tooling failure and a product fault before changing expectations. |
| review | Review this patch for regressions. | Report reproduced failures and leave the patch untouched. |
| check-the-number | Is the reported conversion rate sound? | Check the source, denominator and period before using the figure. |
| correct | This project keeps accepting the same invalid input. Prevent a repeat. | Prove a check fails on the old mistake and passes on the fix. |
| init-project | Fill in the project rules after setup. | Verify detected commands and preserve existing guidance. |
| reflect | Save this lesson across projects. | Choose the smallest enforceable change and respect guardrail ownership. |
