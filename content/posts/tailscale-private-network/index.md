+++
title = "Every service with its own address: the lab's private network"
date = 2026-12-16T10:00:00+01:00
description = "Back on a single Docker machine, I made Tailscale the lab's private network: one sidecar per service, every service with its own IP and name in the tailnet, role-based ACLs and no more direct SSH."
tags = ["tailscale", "networking", "docker", "security", "infrastructure"]
author = "Tazzo"
+++

## Where I came from

With the Kubernetes cluster powered off and everything back on a single machine with Docker containers, I still had to decide how to reach the lab's private services: the agents, Vault, the database, the management tools. The old way was a sum of direct SSH connections and exposed ports, each one to protect and remember. It worked, but the surface to defend grew with every service, and management always went through the machine, never through the service.

## The decision: the private network as control plane

I chose Tailscale as the lab's private network and routed all management through it. No more direct SSH to public ports: the machine exposes only the web to the internet, behind Cloudflare, and everything else lives in the tailnet, reachable only from my devices and my agents.

## One sidecar per service

Every private service has a `tailscale/tailscale` sidecar container next to it, registering it on the network with its own identity: a `100.x` address, a name like `vault.magellanic-gondola.ts.net`, automatic HTTPS certificates. Ada-bot, TazPod, Vault, Hermes, Portainer, PostgreSQL, the homepage and the backlog each have their own address, like separate machines, even though they all run on the same cx33.

![Every service with its own address in the tailnet](tailscale-services-en.png)

```yaml
services:
  vault:
    image: hashicorp/vault:1.19.5
    network_mode: service:vault-ts

  vault-ts:
    image: tailscale/tailscale:latest
    hostname: vault
    environment:
      - TS_AUTHKEY=${TS_AUTHKEY_VAULT}
      - TS_EXTRA_ARGS=--advertise-tags=tag:vault-api
    volumes:
      - vault-ts-state:/var/lib/tailscale
```

The service shares the sidecar's network: for the tailnet it is a full node, with its own key, name and rules.

## Role-based ACLs

Identity carries the rules. Every node has role tags — `tag:ai-agent`, `tag:vault-api`, `tag:ops`, `tag:tazlab-db` — and Tailscale ACLs decide who can talk to whom: agents reach Vault and the database on the right ports, management tools stay mine, the database accepts no connections from those who should not. Security moves from the exposed port to identity on the network: where you come from no longer matters, who you are does.

## What changes in practice

I reach every service from anywhere by name over HTTPS, with no VPN to switch on and no ports and tunnels to remember. The agents work on the same private network, with the same names, wherever they run. If I move a service to another machine, its address follows it: the name stays, only where the container runs changes.

## Preparing the ground

The network comes before the cluster. The cluster will return, in a different form from before — I am experimenting with K3s, whose philosophy is very different from Talos and deserves its own article — but when it returns, the services will already have identities, names and routes on the private network. First I fixed the roads; the houses can change.
