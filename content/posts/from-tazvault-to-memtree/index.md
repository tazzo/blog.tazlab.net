+++
title = "From tazvault to memtree: agent memory in three levels"
date = 2026-12-21T10:00:00+01:00
description = "tazvault is the shared memory of my agents: Markdown under Git, a three-level structure taken from Johnny Decimal and adapted to real work. From that rule I extracted memtree, a public, reusable tool."
tags = ["agents", "memory", "tazvault", "memtree", "git", "security"]
author = "Tazzo"
+++

In the lab I work with several agents, on different machines, and all of them have to start from the same information: what runs where, which rules apply, which work is open, what was decided and why. For this I built tazvault, a shared knowledge base in Markdown under Git: versioned text files, synchronisable anywhere, readable by me and by the agents with no intermediaries and no services to keep running.

At first a well-organised folder structure was enough. Then the base grew: personal life, technical projects, operating rules, job search, backlog. With growth came the real problem, which is not writing information down but finding it again, and above all making it findable by an agent opening a new session with no context. A folder full of documents with no map is just an archive: memory is useful if whoever consults it knows where to look, in what order, and within which boundaries.

## Why not vector memory

The usual answer to this problem is vector memory: embeddings, similarity search, a server that indexes and responds. I tried it, with Mnemosyne and with other solutions, and in my case it proved awkward on the operational side. It requires a model to generate summaries and vectors, a reachable server, network between the agents' machines. Every extra component is an extra dependency and a possible point of failure exactly when the memory is needed. There is also a governance problem: when an agent retrieves a fragment by similarity, it is not immediately clear why that one, nor is it easy to correct the structure by hand when retrieval gets it wrong.

Today's agents can search documents with ordinary tools, provided the documents are organised predictably. I preferred to invest in organisation and access rules instead of retrieval infrastructure: fewer components, more readable behaviour, errors that are easier to diagnose.

## The base: Johnny Decimal

The starting structure comes from Johnny Decimal, Johnny Noble's organisation system. In its classic form it is a three-level hierarchy: areas, categories within areas, and numeric identifiers assigned to individual items. The principle is the one I was looking for: a limited number of levels, one unambiguous place for everything, no folder created on the spot without a rule.

My structure takes that principle but adapts it to a working memory shared with agents. Johnny Decimal stops at three levels: area, category, item. In tazvault the three levels are the reference frame, but below the third level there is everything real work needs: documents, logs, configurations, project materials, with a free internal structure because that is where shapes change from case to case. Rigidity where orientation is needed, freedom where work is done.

## Three levels, always the same

In tazvault the three levels are domain, topic and item: `<domain>/<topic>/<item>/`. The current domains are `life/`, `tech/` and `work/`, with the `backlog/` of open work treated as a navigable area of its own. The first two levels contain only metadata, in a `META.md` file describing what lies below; from the third level on, the structure is free, with one simple rule: every item has a concise `README.md` and, when it grows, a local index.

![Diagram of the memtree structure: Domain, Topic and Item, with META.md at the first two levels and a README.md per item](structure-en.jpg)

*The three-level structure. Levels 1 and 2 hold only `META.md`: the description of what the branch contains, with no working documents. At level 3 every item has its `README.md` and, below it, a free internal structure.*

`META.md` is not one more document to maintain out of habit: it is the card that lets whoever enters — person or agent — understand in a few lines what that branch contains and whether it is worth descending into. Without it, every new session would have to open folders one by one to rebuild the map; with it, the map is already written where it is needed, and the indexer collects it into the general index.

This predictability has a precise practical effect on the agents' work. An agent entering for the first time does not have to explore blindly: it reads the rules, reads the state of the lab, looks at the open work, then descends into the relevant branch. The structure acts as an orientation protocol and reduces the need for a retrieval system that guesses the context.

Two scripts, and only two, hold the base together: an indexer that regenerates the content map and a link checker that reports broken references. The indexer walks the three levels, reads the `META.md` and `README.md` files and produces a compact `index.md`, one line per item with its description: the map an agent reads at startup to orient itself in a single read, instead of exploring the whole tree and consuming context. The link checker verifies that references between documents point to existing files, because a memory with broken links is an unreliable memory. They are pure Bash, with no runtime dependencies: no Python, no Node, no database, no server, no build step. Markdown, Git and system tools. If I change machine or agent, the memory moves with a clone and keeps working.

## From tazvault to memtree

At some point it became clear that the interesting part was no longer tazvault itself, but the rule that governs it. That rule could also serve outside my lab, for anyone working with agents that must share a memory without depending on an external service. So I extracted it into a separate project, memtree: a skill for agents, public and MIT-licensed, installable with the standard skill tools, with documentation at [memtree.tazlab.net](https://memtree.tazlab.net). tazvault remains its living example, the real base on which the rule is tested every day; the two share the same indexer, configured in tazvault.

Memtree also carries an offline explorer: an `index.html` generated inside the base, opened from the file system with a double click, with no local server, with the complete tree, full-text search with result previews, inline `README.md` previews, links between documents and backlinks. Search works without a network too, which for a working memory is the normal condition, not the exception: I consult it locally, synchronise it with Git when needed, and the absence of a network blocks neither reading nor writing.

![The memtree offline explorer in the demo on the site: three-level tree on the left, item card with files, preview and backlinks on the right](explorer-demo.jpg)

*The offline explorer in the demo at [memtree.tazlab.net](https://memtree.tazlab.net): on the left the Domain/Topic/Item tree with filter, on the right the selected item's card, with its files, inline preview and backlinks. The same `index.html` is generated in every initialised base and opens from disk, with no network.*

## Boundaries matter as much as structure

A memory shared between agents raises an obvious security problem: inside it there is personal, work and lab information. My answer was to separate the planes. Secrets do not live in tazvault: they live in a separate encrypted repository, with keys that I open. The memory contains structure, rules and state, not credentials. An agent can read the whole base and know how the lab is built without being able to perform operations that require a key.

It is the same principle I apply to the rest of the lab: explicit boundaries, access through defined points, and what must stay closed staying closed even if the rest is read. The convenience of a single memory must not turn into a single point of exposure.

## What remains when the tools change

In this period I change tools constantly: agents, interfaces and orchestrations last weeks, then something better arrives and I start again. That is the pace of this moment and there is no point pretending it will slow down. What I do not change is the memory: the three-level structure, the text files, Git. Agents pass, the knowledge base remains, and every new agent that enters finds it already ordered, with the rules written down and the open work in its place.

The lesson I draw from this is operational before it is theoretical: invest little in tools, which age quickly, and much in the structure of data and rules, which is the part that survives every change. A company bringing agents into its processes has the same problem at a larger scale: before even choosing the model or the interface, it must decide where knowledge lives, who can read it, within which boundaries, and how it stays ordered when people and tools change.
