# Playbook: feature

1. **Acceptance criteria first.** Write 3-6 short, testable statements of what must be true when this is done (including what must *not* break). If any are guesses, or the work is big, confirm them with the user before building.
2. Look at how similar things are already done in this codebase and follow that pattern.
3. Settle the data shape and the interface first (types, function signatures, API). Use `design.md` if ownership or contracts change across components.
4. If there are genuinely different approaches, sketch 2-3 quickly and pick one with a one-line reason. Use `parallel.md` if the choice needs competing trials.
5. Turn each acceptance criterion into a test (it should fail now). Then build in small steps that each end in a working state, making the tests pass. Remove anything the feature made obsolete.
6. Test behaviour a user can observe, not internal details.
7. Prove it: run the feature for real (app, CLI, API call) and check each acceptance criterion against the actual result. If the project's AGENTS.md names a verify skill, use it and keep the evidence.
8. Follow **dex-mode** section 4 (Code checks), including review and reruns after edits.
9. Commit in small, clearly described steps on a non-main branch. Committing to main or pushing needs the user's explicit OK.
