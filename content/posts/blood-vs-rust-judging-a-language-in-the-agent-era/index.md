+++
title = "Blood vs Rust: judging a language in the agent era"
date = 2026-12-29T10:00:00+01:00
description = "Same problem, same contracts, controlled limits: Rust stays faster to run and build, Blood is close on the large case and produces a smaller binary. The decisive measure is the time to reach the first correct code with an agent."
tags = ["agents", "rust", "blood", "benchmark", "lab"]
author = "Tazzo"
+++

When an agent writes much of the code, the question about a language changes. It is not enough to ask how fast the finished program is, or how comfortable it is for me to write the first version. I also have to ask what it costs an agent to reach a correct version, how clear the errors are when it gets something wrong, and how easy it is to verify that the result is really the one I wanted.

To get a concrete idea, I compared Rust and Blood on the same problem: a dynamic symmetric graph with connected-components computation, in three sizes, from one thousand to one hundred thousand nodes. Same algorithm, same contracts, same random generator, declared machine limits checked on every run: one core, limited memory, no swap during measurement, timeout and watchdog outside the measured process.

The first thing I wanted was for the comparison to be verifiable. The runs were 224 out of 224, half per language, with deterministic parity of results in 15 cases out of 15 and no output-integrity errors. An independent audit checked that resource limits were respected in every test. Without that base, the speed numbers would not have meant much.

On runtime, Rust stayed ahead at every size. On the large case the gap is small: 9.83 seconds against 10.19, that is, Blood 3.7% slower. On the medium case the gap rises to 15.4%, and on the small case to 32.1%. Blood also used a little more memory, between 6.6% and 11.4% more depending on size, but produced a much smaller binary: 246 KiB against 524 KiB.

On building, the picture splits. Blood's clean build was about four times slower, almost seven seconds against less than two. The incremental build, the one repeated during daily work, was instead essentially even, with a slight advantage for Blood. Test execution was also slower in Blood, about 1.5 seconds against 0.9.

The measure I cared about most was another one: the time to reach the first working, verified code, starting from the same contract. In Rust it took 41 seconds, with no correction iterations. In Blood, 3 minutes and 19 seconds, almost five times as long, with several adjustment passes on language details and diagnostics. It is not a measure of the agent's intelligence: it is a measure of how much the language, its documentation and its error messages help whoever writes, human or agent, close the loop between writing, compiling and correcting.

In short, the main numbers are these:

| Measure | Rust | Blood |
|---|---|---|
| Runtime, large case | 9.83 s | 10.19 s (+3.7%) |
| Runtime, medium case | — | +15.4% |
| Runtime, small case | — | +32.1% |
| Memory | reference | +6.6% / +11.4% |
| Binary size | 524 KiB | 246 KiB |
| Clean build | 1.74 s | 6.99 s |
| Incremental build | even | even, slight advantage |
| Test execution | 0.93 s | 1.54 s |
| First working code | 41 s | 3 min 19 s |

This changes how I read the overall result. If I looked only at runtime on the large case, I would say Blood is close to Rust and that the small binary is a point in its favour. If I look at the whole work cycle, Rust remains the solid reference: faster to run, faster to build from scratch, and much quicker to bring to a first correct version with an agent.

Blood does not come out diminished by this comparison, but with a precise question it has to answer. A stricter, less widespread language asks a price: fewer examples around, diagnostics to learn, longer start-up times. That price makes sense only if in return it gives something measurable, for example fewer errors in production, stronger guarantees or simpler maintenance over time. In this test that advantage was not the object of measurement, so I can neither claim it nor rule it out.

There is also the limit of the test itself: one problem, synthetic, single-threaded, on a shared machine. It is not a general ranking of languages and says nothing about what would happen in a real system with network, disk and concurrency. It does say something useful about method, though: in the agent era, a language is judged over the whole cycle, from the first line written by the agent to independent verification of the result, not only on final execution time.
