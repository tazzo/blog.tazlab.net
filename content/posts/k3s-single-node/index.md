+++
title = "K3s on a single machine: Kubernetes without the cluster"
date = 2026-12-18T10:00:00+01:00
description = "After a year of a real Kubernetes cluster and the move back to a single Docker machine, I put the public websites on single-node K3s with Flux CD: what I kept, what I threw away, and why the agents stay outside in Docker."
tags = ["kubernetes", "k3s", "flux", "docker", "infrastructure"]
author = "Tazzo"
+++

For a year my lab was a real Kubernetes cluster: Talos nodes on Hetzner and Proxmox, Longhorn for distributed storage, MetalLB, cert-manager, Prometheus. It worked, and it taught me a lot. But in December I redesigned everything around a single virtual machine, and the public websites — blog, wiki, ambrogio, teaching — first landed in Docker containers behind Caddy.

Docker worked fine, but I missed the part I liked most about the cluster: declaring in Git what should run and letting the system reconcile, with automatic image updates and zero-downtime rollouts. The question was whether Kubernetes made sense on a single machine, with 4 vCPUs and less than 8 GiB of RAM shared with the AI agents, Vault and the rest of the platform.

The answer is K3s: the lightweight Kubernetes distribution, a single binary, designed for the edge too. Since 18 December the websites run on single-node K3s on that same machine, managed by Flux CD as before.

## What I kept and what I threw away

Before migrating I took a full inventory of the old cluster's Flux components, splitting them into three groups: reuse, remove, adapt.

Reused almost unchanged: the Flux controllers, the application definitions, the image update automation (ImageRepository, ImagePolicy, ImageUpdateAutomation) that publishes rollouts with immutable tags, and Reloader, which restarts pods when a Secret or ConfigMap changes.

Removed: Longhorn — distributed storage on a single node is weight without purpose, K3s already has local-path —, the PostgreSQL operator, Dex and oauth2-proxy, the kube-prometheus monitoring stack, too heavy for the machine, and the retired applications. PostgreSQL, when needed, runs outside the cluster in Docker: a database is a stateful service, it does not need an orchestrator to stay up, and keeping it outside simplifies backup and restore.

Adapted: the old cluster expected a kube-flannel DaemonSet that does not exist in K3s, because Flannel is inside the binary — without removing that check, Flux would wait forever. And Traefik, which used to get an address from the cloud load balancer, now sits on a local NodePort behind Caddy.

## Caddy in front, Traefik inside

The network choice was conservative: Caddy stays at the edge, on ports 80 and 443, manages the Let's Encrypt certificates and sits behind Cloudflare. It forwards requests to Traefik inside K3s, which keeps routing them according to the Ingress resources declared in Git. The loopback hop costs a fraction of a millisecond, and in exchange I could migrate one website at a time with no downtime: first a pilot site, then the others. If K3s is under maintenance, the public edge stays up.

## Websites inside K3s, agents outside

The cluster only holds the public websites: stateless applications that can be restarted, updated and replaced at any time. Everything else stayed outside, in Docker containers on the same machine: the AI agents, Vault, the internal tools. This is not a fallback, it is a precise division. Agents need persistent volumes, direct access to the private network and long lifecycles; putting them in Kubernetes would add manifests and complexity without giving anything back. The websites, on the contrary, gain from controlled rollouts and automatic updates. Each workload sits where it performs best: K3s for what is declarative and replaceable, Docker for what is stateful and personal.

## etcd from day one

K3s uses SQLite as its datastore by default. I installed it with `--cluster-init`, that is with embedded etcd, like a real cluster: it costs a few tens of MiB of RAM more, but it lets me try adding and removing nodes — servers and workers — without migrating the datastore or rebuilding everything. The single node is today's configuration, not a dead end: the declarative structure is the same one that would run on three nodes.

The migration happened in four verified steps in one day: cluster and Flux bootstrap with no workloads, platform skeleton, a pilot website, then the others, with probes and resource limits added where they were missing. Probes matter: without a readinessProbe, Kubernetes can send traffic to a pod that is not ready yet; with probes, the rollout waits and a broken image stops by itself.

## The point

Kubernetes on a single machine is not about scaling: it is about keeping a way of working. I declare in Git what must exist, Flux applies it, images update themselves with immutable tags, rollouts do not take the websites down. The cluster has become a replaceable detail — one node today, three tomorrow if needed — and the knowledge lives in the manifests, not in the machine.

It is the same philosophy as the rest of the lab: declarative infrastructure, quickly rebuildable on any machine, without the system depending on a particular piece of hardware.
