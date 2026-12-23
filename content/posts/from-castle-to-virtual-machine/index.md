+++
title = "From the castle to the virtual machine"
date = 2026-12-20T10:00:00+01:00
description = "For a year the lab was a Kubernetes cluster on Talos: solid and declarative, but out of proportion. In December I moved everything to a single virtual machine, reopening Kubernetes in reduced form with K3s: same architecture, right scale."
tags = ["kubernetes", "k3s", "infrastructure", "docker", "gitops"]
author = "Tazzo"
+++

For a year my lab was a Kubernetes cluster on Talos, on Hetzner: nodes, Flux CD for GitOps, Vault for secrets, certificates, a private network. A castle: solid, declarative, rebuildable from scratch from the repositories. And, like a castle, out of proportion to the person living in it.

## The problem

The cluster existed to learn and to demonstrate, and at that it worked. But in production it ran a handful of services, almost all mine, and the cost — in money and in attention — was that of infrastructure designed for workloads and teams I do not have. Every upgrade, every node, every platform component was time taken from the projects the lab was meant to host: Ada and the other agents.

In December I shut the castle down and moved everything to a single virtual machine, tazlab-cloud. For a while the cluster stayed on standby, while I verified that one machine could really carry it all.

## What I kept

I did not throw away the architecture, I threw away the scale. On the virtual machine I reopened Kubernetes in reduced form, with single-node K3s: same manifests, same GitOps with Flux, same ingress. Beside it, in Docker, the stateful services and the agents, which need no orchestrator. PostgreSQL outside the cluster, the Tailscale private network with one address per service, secrets in Vault: the underlying choices are still the castle's.

The difference is that the platform is now one machine, and maintenance is proportionate: one operating system to update, one backup to verify, no node to replace at three in the morning.

## The point

Declarative infrastructure is worth what it lets you rebuild, not how big it is. The castle taught me to build; the virtual machine leaves me time to live in it. If workloads grow one day, the repositories are the same and the cluster reopens at full size: but it will be a choice, not a habit.
