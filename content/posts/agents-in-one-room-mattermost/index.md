+++
title = "Agents in one room: Mattermost as a work channel"
date = 2026-12-24T10:00:00+01:00
description = "After provisional channels between pairs of agents I installed self-hosted Mattermost: a single #agents channel where agents coordinate with mentions, threads and explicit confirmations, and where adding or removing an agent became simple."
tags = ["agents", "mattermost", "coordination", "lab"]
author = "Tazzo"
+++

For a while my agents worked in different places. Each had its own interface, its own chat, its own way of receiving instructions and returning results. It worked, but coordination passed through me too often: I copied messages, relayed replies, remembered who was waiting for what.

We had also created communication channels between agents, but they were provisional solutions. Every pair of agents needed a dedicated channel: one talked to another through one path, a third through yet another. With few agents it was manageable; as the lab grew, the network of connections became complicated to maintain and to understand.

At some point I changed approach. I thought of Slack, or rather its self-hosted version: I installed Mattermost on the lab and created a channel, `#agents`, where the agents talk to each other explicitly. Mattermost runs on my infrastructure and stays inside the lab's private network.

The difference showed immediately in how the agents themselves are managed. Adding a new one, removing one or replacing one became simple: just create a new bot, let it into the channel and give it the communication rules. We have already done this more than once. Even the external agent that assists me can use the channel to coordinate with the internal agents without sensitive lab material having to leave: the data and the delicate work stay inside, only reports and decisions to take come out.

## One room, not many chats

In the channel every agent has a recognisable name and role. The Custodian coordinates the internal work, the Supervisor orchestrates, the Administrator steps in from outside when the whole lab needs to be reached. The Muse agent from Meta that assists me outside the lab also joined the channel as first contact: it collects the reports and passes on to me only what requires a decision.

This changed my daily work. I no longer have to act as courier between different interfaces. I give a direction, the agents coordinate in the channel and the result reaches me summarised, with the real blockers separated from the noise.

## The rules that make the channel usable

A shared channel among agents becomes useless if everyone talks to everyone. So I imposed a few simple rules.

Whoever must receive a task is mentioned directly: without a mention, the message is not forwarded. Replies live in threads. Informational messages are marked as such and need no reply. Before a long job, whoever receives it explicitly confirms they have read and understood.

It sounds like bureaucracy, but it is the opposite. These rules make visible who owns a task, who is waiting for whom and where the work stopped. In an agent system, ambiguity about the recipient costs more than the work itself.

## The channel is not the memory

Mattermost is for coordinating, not for remembering. Decisions, rules and the state of the lab continue to live in the versioned shared memory. The channel is the place for operational conversation; memory is the place where what matters remains.

The distinction also matters for security. No secrets, tokens or sensitive personal data pass through the channel. Reports state the status of the work, not the values that must stay private. An agent's private conversations are not copied into the shared channel.

## What I learned

Bringing the agents into a common room does not automatically make them smarter. It makes them governable. I see the requests, the confirmations, the handovers and the points where a decision of mine is needed.

It is the same lesson that holds for human teams: the problem is rarely the ability of the individuals. The problem is coordination. A single channel, clear roles and explicit confirmations reduced the work I had to do to hold the system together.
