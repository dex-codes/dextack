# Playbook: feature

1. Restate what the user of this feature should be able to do, and how we'll know it works.
2. Look at how similar things are already done in this codebase and follow that pattern.
3. Settle the data shape and the interface first (types, function signatures, API). Get those right and the rest gets simple.
4. If there are genuinely different approaches, sketch 2-3 quickly and pick one with a one-line reason.
5. Build in small steps that each end in a working, checkable state. Remove anything the feature made obsolete.
6. Write tests for behaviour a user can observe, not internal details.
7. Prove it: run the feature for real (app, CLI, API call) and check the actual result, not just the tests.
8. Commit in small, clearly described steps. Don't push without Dex's go-ahead.
