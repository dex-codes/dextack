---
name: check-the-number
description: Vet a number before anyone reports or acts on it, whether it is a speedup, a benchmark, a metric, a cost, or a figure in a report, update or email. Gives a clear verdict with its evidence. Use after measuring something, before a number goes into a PR, update or decision, or for "is this number right?".
---

# check-the-number

A number is a claim. Before it is reported or acted on, find out what it really measured.

## 1. Write the claim first
Write the sentence you would ship, e.g. "export is 30% faster at p50 on the 60k-row dataset" or "support tickets fell 18% in November". Everything below tests that sentence. Note the decision it will drive and what result would change that decision.

## 2a. A measurement you ran (performance, load, benchmarks, evals)
1. **Did the work happen?** Confirm it ran inside the timed part: rows written, request reached the server, result used. Caches, skipped paths and lazy code produce fast numbers for work that never happened.
2. **Did it error?** Count failures, timeouts and wrong outputs. Errors are often fast.
3. **Is it repeatable?** At least 5 runs per side, alternating A, B, A, B. Report the median and range. A gap smaller than the run-to-run spread is "no measurable difference".
4. **Was it fair?** Both sides set up like production: release build, same data, same settings, same warm or cold caches. If one side ran untuned, you compared settings, not code.
5. **What limits it?** Name what stops it being twice as fast (CPU, disk, network, a lock, the load generator itself), from measurements taken during a run, not a guess from reading code.
6. **Is it possible?** Check against hard limits (bandwidth, cores). Removing something that takes 10% of the time can make it at most about 11% faster. A result past a limit measured something else.
7. **Does it matter?** Also measure the end-to-end path a user waits on, and give the small result as a share of it.

For a quick ballpark the user asked for, one run is enough: still check 1 and 2, and say it is one run.

## 2b. A figure in a report, update or decision
1. **Source:** where it comes from (system, query, spreadsheet, person). If you can't trace it, it is unverified.
2. **Recompute** it from the source where you can. Check arithmetic, units, currency, and percent vs percentage points.
3. **Like with like:** same definition, time period and scope as whatever it is compared with.
4. **Base and size:** a 50% rise from 2 to 3 is not a trend. Is the sample big enough to mean anything?
5. **Other explanations:** seasonality, a one-off event, a change in how it is counted, missing data.
6. **Precision:** don't report more precision than the source has.

## 3. Verdict
Lead with one of:
- Measurement: **faster / slower / no measurable difference / inconclusive**
- Reported figure: **confirmed / differs (give the correct figure) / unverifiable**

Then the number with its unit, the run count and range (or the source and period), and what limits or explains it. Call it inconclusive or unverifiable, naming the gap, if you couldn't check 2a.1, 2a.2, or the source in 2b.1.

Put one main number in a PR or update. Keep the runs, ranges and evidence in notes alongside it.
