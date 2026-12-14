# Playbook: bug fix

1. State the bug: expected behaviour, actual behaviour, how to trigger it.
2. **Reproduce it first.** Ideally as a failing automated test; otherwise a script or exact manual steps. No reproduction, no fix: if you can't reproduce, report what you tried.
3. Find the root cause: trace from the symptom back to the first place things go wrong. Write the cause in one sentence.
4. If two fixes built on the same assumption have failed, stop and test that assumption directly.
5. Make the smallest fix at the root cause. Don't add guards that hide the symptom.
6. Prove it: the reproduction now passes, and the existing tests still pass.
7. Check nearby: could the same cause break anything else? Note it.
8. Commit in small, clearly described steps. Don't push without Dex's go-ahead.
