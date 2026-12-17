+++
title = "Ada, from the team to the housekeeper: why one agent that delegates"
date = 2026-12-14T10:40:00+01:00
description = "Ada's first model was a permanent team of agents with names and roles. It consumed too much and got stuck often. The move to a single coordinating agent that delegates to temporary workers, and the comparison with DeepSeek's super agent prototype."
tags = ["agents", "ada", "orchestration", "deepseek", "reliability"]
author = "Tazzo"
+++

In the [first article on Ada](/posts/ada-the-house-of-agents/) I described the migration night and the operating rules that came out of those problems. I had closed with an open question: the permanent team of agents consumed a lot of resources and got stuck often. In this article I explain what I changed and why.

## The initial model

Ada was born on Pi Durable, a library for durable agents: agents that keep their state and resume work after a restart. The first model was the multi-agent one: several permanent agents, each with a name, a role and a written mandate. Ada administered, Enrico was the engineer, Renato researched, Orfeo organised, Debora designed.

The idea was reasonable: split the work by competence, like a small team. In practice three problems emerged.

The first is consumption. Every permanent agent maintains its own context and rereads it at every turn. With five or six active agents, most of the resources went into keeping the conversations alive, not into the work.

The second is coordination. The agents had to pass information to each other, and every handoff was a point where context was lost or duplicated. The cost of coordinating the team grew faster than the work done.

The third is getting stuck. An agent waiting for another, a queue nobody emptied, a task assigned to someone who could not do it: with several permanent actors, establishing who was responsible for a wait became difficult.

## The new model

I changed the structure. Now there is a single coordinating agent, Ada, deliberately lean: she does not do the work herself, she can only delegate. The work is done by temporary workers, created for a specific task, with a defined scope and a deadline. When the task ends, the worker is removed.

This solves the three problems directly. Consumption drops, because there is only one permanent context and the workers carry only the information for their task. Coordination simplifies, because every worker answers to a single coordinator and receives an already delimited task. Waits become visible, because every wait has a single owner: Ada.

The rules from the first article remain: written mandates, verified outcomes rather than declared ones, limits on repeated loops, recorded renunciations. What changes is who applies them: no longer a team checking each other, but a coordinator that assigns, verifies and closes.

## The comparison with DeepSeek's super agent

While I was making this change, DeepSeek published a research prototype called super agent. I studied it and the similarity with the new Ada struck me: events arriving from outside, rules that distinguish information from permission, written mandates, accepted work becoming a task with a clear scope, a worker with its own session executing it, and the human operator intervening only for decisions and results.

I did not copy that prototype: Ada had already become practically the same thing, starting from the problems of my lab. From the comparison I took inspiration for a couple of details, but the direction was already that one. I consider it a useful confirmation: when two independent paths arrive at the same structure, that structure probably answers a real problem, which in this case is the cost of the attention of whoever supervises the agents.

## Conclusion

The lesson is simple. More permanent agents does not mean more capability: it means more contexts to maintain, more coordination and more waits without an owner. A lean coordinator delegating to temporary workers costs less, is easier to control and makes clear who answers for every task.

Ada's house remains. The inhabitants have changed: no longer a fixed team, but a housekeeper and workers who arrive for a task and then leave.
