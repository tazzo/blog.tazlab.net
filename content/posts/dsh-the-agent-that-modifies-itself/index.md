+++
title = "DSH: the agent that modifies itself"
date = 2026-12-23T10:00:00+01:00
description = "After Ambrogio, Ada and Hermes I tried DSH, DeepSeek Harness, again: its ready-made plugin system let me build, in a few hours, key unlocking without a terminal and the lab panel, with layered security boundaries."
tags = ["agents", "plugins", "security", "lab"]
author = "Tazzo"
+++

Over the last few months I have worked a lot on agent orchestration. I built Ambrogio first, then Ada, understanding the problems as I went and trying to improve each time according to the uses I wanted to make of them. Ada did things properly, but often took a long time: it checked and re-checked, and the pools and verifications were cumbersome to get working well. I installed Hermes twice and shut it down twice, because I did not use it: I was more comfortable with terminals, faster and more direct for the way I work.

I had already tried DSH, DeepSeek Harness, too, and shut it down for lack of use. I came back to it after evaluating other options: DSH Super Agent, which however is a prototype, works on a single repository and is designed for different situations; and Tencent Octop, which seemed too huge for what I need. Looking at Super Agent I told myself to try DSH again, because it has something I had been looking for for a long time: a plugin system already ready for self-modification. That is what I was trying to achieve with Ada, building it myself; here the mechanism already exists.

## The second try

I installed DSH in a container on the lab, alongside the other agents, reachable only on the private network, with its own address in the tailnet like the other services. This time the approach was different: not evaluating the agent in the abstract, but immediately trying to use the plugins and seeing how far I could take it, up to the point I need.

The answer came within a few hours. Adding and removing pieces from its interface is easy, the mechanism is already ready and the engine underneath is flexible enough to make it do many things. I immediately started removing friction, starting with the one that weighed on me most: unlocking the keys.

## The first plugin: keys without a terminal

To unlock gopass, the lab's secrets vault, I had to open a terminal every time and type by hand. It can be done, but it is cumbersome, and keyboard shortcuts in web terminals work intermittently: arrows, Ctrl, Tab are sometimes there, sometimes not.

With DSH I asked for a mini plugin and it built it: two buttons to open the keys, divided into less and more sensitive sections, without going through the terminal. The important point is not convenience, it is the boundary: I enter the password in a dedicated panel and it does not pass through a language model that sends data around. The vault opens, the agent can work, and the secret stays where it should. A small initial configuration error, fixed, and since then it works.

Right after that I started writing the TazLab plugin, which integrates the things I need to manage the lab, and the plugins ended up in a dedicated repository, `tazzo/dsh-plugins`, so they can be versioned and reinstalled. DSH also joined the Mattermost channel where the agents talk to each other, and a router holds together the web interface session and the messaging one, with asynchronous workers for long jobs.

## Layered security

An agent that can modify itself and manage a lab poses an obvious security problem, and the answer was to layer the boundaries. To reach the interface you go through the private network: even getting there is not easy. The web interface requires a token. The agent runs in a container, and without opening the key vault it cannot do much: it can describe how the lab is built, but that is not secret information. The keys stay locked until I open them, with the daily unlock; at every container recreation they lock again.

It is the same principle I apply to the rest of the lab: every boundary is explicit, every access passes through a single point, and what must stay closed stays closed even if the rest is read. Plugin flexibility must not become an open door.

Within a few hours the new agent had taken the place of the old ones. The less sensitive things — remembering my thoughts, writing the articles, following the shared memory — are done by Meta's Muse agent; the internal, more sensitive lab things are done by DSH. I switched Hermes off immediately, and there was no longer any point in keeping Ada on. I am not saying DSH is better than Ada at everything: I had worked with Ada for a long time and it did many things well. Simply, I no longer missed it.

## Ad hoc interfaces, through plugins

The thing that interests me most, looking ahead, is the model. An agent with a mature plugin system is a flexible base for building ad hoc interfaces for ad hoc problems: you add the plugins you need, you remove the free-form part if it is not needed, you create targeted plugins for targeted tasks. For my lab it is already useful this way; for a client or a company it could be the way to bring an agent inside a specific process without building everything from scratch every time, and without giving up security boundaries.

## Tools that pass

Since this age of artificial intelligence began, changes are almost daily. A new tool, within a month or two, is already old: before, a better alternative arrived in a year or two, now it arrives in weeks. What you need to learn, as long as the speed stays this high, is to understand what is happening and where things are going, settle on a tool that serves you, and when a better one arrives be flexible and change.

Over the last year it has happened to me several times: I built a tool, used it with satisfaction, and shortly after replaced it because a better one had arrived. The tools built last year I have abandoned all of them. It will probably happen to what I am using now as well: soon it will be superseded, and there will be something ready-made that covers this work. It is not a problem to solve: it is the rhythm of this moment, and knowing how to read it is part of the craft.
