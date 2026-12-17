# Playbook: supervise a long task

1. Define success in observable terms, failure signals and any deadline or retry limit. For multi-stage work, list the milestones and the check that unlocks each next stage. Confirm unclear or large acceptance criteria before building.
2. Check live state before starting. Identify the exact job or process, its owner, inputs, output location and last verified milestone. Reattach to existing work when possible. A request to watch grants no permission to restart, cancel or change it.
3. Prefer completion notifications. Otherwise wait between checks, spacing them further apart while nothing changes. Inspect a meaningful progress signal such as the last completed item or a new output. Report milestones, changed risks or decisions without repeating unchanged status.
4. If progress stalls, check logs, dependencies and actual output before intervening. Retry only a known transient failure when authorised, safe to repeat and within the limit. Before retrying, confirm the earlier attempt cannot duplicate effects. Stop at an approval boundary, exhausted limit or unrecoverable failure.
5. On completion, verify the expected result directly against the success criteria. A process exit alone proves too little. For code changes, return to dex-mode's code checks. Clean up only temporary processes you started for the task.
6. Report the final state, evidence and any remaining work. If interrupted, use `handover.md` with the last verified milestone, safe identifiers and next check. Never claim ongoing monitoring without an active mechanism.
