# Playbook: design and architecture

1. Frame the decision. Name the user outcome, constraints, behaviour to preserve and a concrete example that would rule out a design.
2. Trace that example through the existing code from entry point to observable result. Identify who owns each piece of state, who can change it and which callers rely on it. Cite the files. Mark assumptions.
3. Sketch the smallest viable change. For each affected boundary, show inputs, outputs, validation, error handling and what happens on retry or partial failure. Prefer one owner and types that prevent invalid states.
4. Compare genuinely distinct alternatives against the same example. Include keeping the current design when viable. Consider compatibility, failure modes, migration cost, reversibility and how to test it. Identify the fact that would change the choice.
5. Test the riskiest assumption with a read-only check of callers, tests or sample data. If evidence is missing, name the smallest experiment and what result would settle it. Use `parallel.md` for competing trials only within the agreed scope.
6. Recommend one option with the trade-off and evidence. Give the first independently testable step, acceptance criteria and any rollback or approval needed. Stop here for a design request. For authorised implementation, return to the build checklist.
