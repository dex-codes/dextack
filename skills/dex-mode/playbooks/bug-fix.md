# Playbook: bug fix

1. State the bug: expected behaviour, actual behaviour, how to trigger it. That expected behaviour is the acceptance criterion.
2. **Reproduce it first, as a failing automated test** wherever possible; otherwise a script or exact manual steps. No reproduction, no fix: if you can't reproduce, report what you tried.
3. Find the root cause: trace from the symptom back to the first place things go wrong. Write the cause in one sentence.
4. If two fixes built on the same assumption have failed, stop and test that assumption directly.
5. Make the smallest fix at the root cause. Don't add guards that hide the symptom.
6. Prove it: the reproduction now passes, and the existing tests still pass.
7. Shift left: ask why the existing checks didn't catch this. If a test, type, lint rule or check would have, add it, so this class of bug fails at commit time next time. If this kind of bug has happened before, use the **correct** skill.
8. Check nearby: could the same cause break anything else? Note it.
9. Run `dextack check` and fix everything it reports. Never use `--no-verify`.
10. Run the **review** skill (Standard) on the diff and fix every proven finding.
11. Commit in small, clearly described steps. Don't push without the user's go-ahead.
