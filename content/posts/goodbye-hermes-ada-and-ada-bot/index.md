+++
title = "Goodbye Hermes, Ada and ada-bot"
date = 2026-12-26T10:00:00+01:00
description = "I removed Hermes, Ada and ada-bot from the lab: DSH and its plugins rebuilt Ada's structure in a few days, and in these years of fast change you have to know how to let superseded tools go."
tags = ["agents", "lab", "dsh", "orchestration"]
author = "Tazzo"
+++

On 25 December I removed Hermes, Ada and ada-bot from the lab. I did not delete them as projects: repositories and secrets are preserved, so I could reinstall them. I removed containers, network sidecars, images and working directories, recovering about 21 GB. It is an operational shutdown, not a deletion of history.

I had installed Hermes twice and shut it down both times. It was cumbersome compared with the terminals I use every day: it added a layer, but did not give me enough extra control to justify it. Ada was different. I had built it as a multi-agent orchestrator, with checkpoints and recovery after crashes or restarts. It taught me a lot about delegation, queues, checks and security boundaries. But it was slow: controls, pools and intermediate steps made every job heavier. ada-bot was its operational channel; when Ada stopped being the centre, it lost its purpose too.

The decisive step was DSH and its plugins. Within a few days I had rebuilt Ada's entire structure, with some aspects better than the starting structure. Ada had worked well, but DSH already did that job, did it well, and with a slightly different structure that adapted easily to my way of working. It is a versatile, well-built tool, and I fell for it fairly quickly precisely because it adapts to different workflows.

Removing them does not mean those systems were wrong. It means the context changed. At the beginning I built precise structures to keep models on track: tasks, queues, detailed projects, deep research before implementation. That was needed, because models were less able to organise themselves. With Ambrogio first, then Ada and ada-bot, I gradually loosened the rails. Now models check their work, write tests, close jobs and often think of cases I had not foreseen. Leaving them freer, inside clear boundaries, has become faster and often produces better work.

The delicate point is no longer forcing them into a rigid procedure. It is governing them: clear requests, separation between sensitive and non-sensitive work, shared memory, independent checks and the ability to reconstruct what was done. In my lab the existing security settings help here too: new agents tend to copy and repeat them, keeping a level consistent with the rest of the system.

That is why I kept what is needed to restart, but switched off what I do not use. An agent lab must stay light: every running service consumes disk, attention and maintenance. In these years of absolute speed of change you have to know how to let things go and ride the wave, knowing you also take wrong directions. Things change very fast: you have to change fast, try new things, see if they work and use them until the moment comes to leave them. When a tool is superseded, keeping it running out of affection becomes a cost. Hermes, Ada and ada-bot remain in the path that brought me here; they do not need to stay switched on to prove it.
