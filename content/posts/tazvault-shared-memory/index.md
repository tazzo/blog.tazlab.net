+++
title = "tazvault: the shared memory of my agents"
date = 2026-12-17T10:00:00+01:00
description = "After Mnemosyne and Hindsight I went back to folders: tazvault and tazlab-secrets, two Git repositories that are enough to start again on any machine, with any agent, in ten minutes."
tags = ["agents", "memory", "tazvault", "gopass", "portability"]
author = "Tazzo"
+++

Before building memory systems for my agents, I already had a folder system. Then I moved to skills, built Mnemosyne, a vector memory, and tried Hindsight.

These systems work, but in my case they are inconvenient: they need language models for summaries and vectors, a server reachable by agents working on different machines, a private network to connect them. Every added piece needs maintenance.

I went back to folders, in a more orderly way: tazvault, a Git repository of text documents, split between personal life and technical work, with written rules for whoever accesses it. Each agent syncs before writing and signs with its own name. Agents are now capable of searching on their own: I point them to the entrance, they read the rules and find what they need, with no pre-indexed knowledge.

The biggest advantage is portability, in the same philosophy as the rest of the lab: being ephemeral, moving everything in an agile way, as when my home computer broke and automated cluster, containers and backups let me start again elsewhere. Next to tazvault I keep tazlab-secrets: a repository with the lab's secrets, encrypted with gopass, which manages them with Git and GPG and makes them available only to whoever holds the keys. The two folders are enough: I download them on any computer, have an agent read the directives, open the keys for it, and in ten minutes I am working on a new machine, with access to the VPN and the lab.

It happened recently with Meta's Muse agent: it read the rules in tazvault and we organised ourselves right away, the agent prepares and publishes on the blog, my machines install, with almost nothing to build. I switch the same way between Codex, Claude, Gemini and DeepSeek: each one finds what the others wrote and continues from there.

Servers and vector databases can be useful in other situations, but for the way I work the disadvantages do not stand up to two folders. I will stop using the old types of memory and continue with tazvault.
