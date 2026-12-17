+++
title = "Ada: a house of agents that does not fall asleep"
date = 2026-11-18T10:40:00+01:00
draft = false
description = "Ada is the lab's multi-agent orchestrator: a housekeeper and a team of agents with written roles and mandates. The night of the migration to Hetzner, the seven problems encountered, the solutions adopted, and the five operating rules born from those errors."
tags = ["agents", "ada", "orchestration", "security", "reliability"]
author = "Tazzo"
+++

I had never written about Ada on this blog. Since October, however, she is the part of the lab that works the most: while I teach, she keeps activities in order. In this article I introduce her, starting from the night when her migration to a new machine nearly stopped her.

## What Ada is

Ada is a multi-agent orchestrator written in TypeScript. A durable engine coordinates a team of agents that share one database and one machine. Ada administers the work, Enrico handles engineering tasks, Renato does research, Orfeo organizes, Debora designs, and other agents are created when needed.

Each agent has a role, a defined set of tools, and a written mandate stating what it may do. The mandate matters: an agent without explicit boundaries may intervene where it should not, or stop and wait for instructions. Defining roles and permissions in advance reduces both risks.

## The migration and its problems

Between 27 and 28 October I moved Ada from an LXC container on the home PC to a Podman container on a Hetzner machine. Seven problems occurred during the migration. I describe them in order, with cause and solution.

**1. Code inside the image.** Ada's code had been copied inside the container image. That is normal practice for a program that does not change, but Ada modifies her own code: restarting the container reloaded the same image and therefore the same code. Nine restarts produced no effect. The solution was to move the code to a persistent volume and keep only the runtime environment in the image.

**2. A truncated secret.** A secret-reading command, used with an option for single-line values, truncated a multi-line certificate. The system received only the header, 27 bytes, and rejected the certificate. The cause was the wrong option, not the certificate. The solution was to use the full read for multi-line secrets.

**3. The engine runs the working directory.** A half-written file, referencing a function that did not exist, prevented the engine from starting, because the engine runs the code in the working directory rather than the last complete commit. From outside, it looked as if the container did not restart. The solution was to start the engine only from complete, verified commits.

**4. One incomplete row blocked the panel.** One row in the agent roster lacked a conversation identifier. The error brought down the whole control panel, not just that agent's page. The solution was to isolate errors: a defective row must be reported and skipped, not block everything.

**5. An unreliable restart command.** The restart command replied that the operation had been interrupted and possibly partially executed, but the process had not restarted. A message like that does not tell you what happened. The solution was a simple, verifiable restart channel: a signal file that triggers the restart, and a log line confirming the new process has started.

**6. A queue without a limit.** The mechanism that reports pending work produced 4560 notifications addressed to an idle orchestrator, and a deployment lock stayed active for 90 minutes without its 30-minute safety valve firing. The solution was to cap the number of notifications, with growing pauses between attempts, and to verify that locks actually expire.

**7. A backup copy that never finished.** The database copy, running while the database was being written, restarted at every change and never completed, blocking deployment. The solution was a copy method consistent with ongoing writes, separated from the deployment procedure.

Overall, that night we recorded 363 failed tool calls, 41 turns closed in error without the cause in the log, 72 faults reported by health checks, and 28 automatic recoveries. It was not an unlucky night: it was a system that needed fixing in several places.

## The five rules adopted

From that night's problems we derived five operating rules:

1. **Every wait has an owner and a deadline.** If an agent is idle with open work, the system treats it as a fault and reports it.
2. **The outcome of an operation must be verified, not declared.** A restart has succeeded when the new process writes its startup line, not when the command replies.
3. **Every repeated cycle has a limit and a growing pause.** Notifications and attempts must not accumulate unchecked.
4. **A blocking check must name the precise problem.** Stating which check failed and with what values allows intervention; a total error count is not enough.
5. **Whoever gives up a task must declare and record it.** Passing a problem upward without a clear record leaves the work without an owner.

There is also an architectural rule: replacing the running code is done by one component only, the host; the agents write the code. If two components both decide what is running, their information will eventually diverge.

## Control and security

Two choices concern agent control. First: Ada can delegate work to sub-agents, but they operate read-only. They can read, search, and inspect, not write or run commands. Second: deploying a new version requires external verification, checking system health, the number of active agents, database integrity, and a trial turn. If a check fails, the system automatically returns to the previous version.

These choices limit possible damage. An agent that modifies its own code, delegates to other agents, and works without continuous supervision is useful only if its boundaries are clear: what it can see, what it can change, and how far the consequences of an error can spread.

## Conclusion

The main lesson of that night is not about the language model, but about the context in which the agent operates: the information it sees, the tools it can use, and the limits within which it may act. With clear boundaries, external verification, and defined deadlines, the same agent works reliably; without them, even a good model produces unpredictable results.

Open work remains: the settings menu in the panel, more complete error-cause logging, and enabling the engineer agents for ordinary tasks.

One last observation. The permanent team with names and roles, the model we started from, consumes many resources and gets stuck often. I am evaluating a different model: a single, lean coordinating agent that delegates to workers created for a specific task and then removed. I will write about it in a future article.
