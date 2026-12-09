+++
title = "Beyond the Kubernetes Castle: Why I Am Moving TazLab onto Fly.io MicroVMs"
date = 2026-12-09T10:40:00+01:00
draft = false
description = "After almost a year on Kubernetes and the emergency move to Hetzner, the lab changes course: why three cloud virtual machines for four static sites no longer made sense, the KVM limit on shared VPSs when isolating the agents, and the first leg of the migration to Fly.io."
tags = ["kubernetes", "flyio", "microvm", "caddy", "hetzner", "vault", "devops", "migration"]
author = "Tazzo"
+++

In the [previous article](/posts/the-pc-broke-and-the-move-to-hetzner/) I described how the thermal failure of the home PC forced the **Ephemeral Castle** to relocate to the Hetzner cloud within two hours. That night had proved in the field the soundness of the separation between Terraform and Flux CD: physical machines may give way, but infrastructure governed by code rises again elsewhere without losing data.

A few weeks after that emergency recovery, though, I made a sharp decision in the opposite direction: **switch the Kubernetes cluster off for good** and start migrating the whole TazLab ecosystem onto **Fly.io**. This article explains why that turn happened, the numbers that made it unavoidable, the first architectural choices for moving the web front and the roadmap for bringing databases, vector memory and agents to the new home too.

---

## The balance sheet of a year on Kubernetes: when theory meets reality

The lab's Kubernetes cluster was born between October and December 2025. From day one I knew that orchestrating Talos Linux nodes, distributed storage with Longhorn, automated certificates, Traefik Ingress, the Tailscale operator and a dedicated **HashiCorp Vault** instance to serve a handful of personal sites was a plainly oversized choice.

But that was not a flaw of the project: it was its purpose. I already knew the architecture of Kubernetes on paper, but there is a huge distance between studying a theoretical model and keeping it alive in production in front of real edge cases. During almost a year of work on the cluster and dozens of laboratory articles, the system forced me to face concrete problems that no introductory guide puts on the front page:

- **Rigorous secret and PKI management:** integrating an external Vault with the **Vault Secrets Operator (VSO)** to rotate dynamic credentials on PostgreSQL and issue mTLS certificates to the pods, discovering in the field details such as the literal comparison of the `bound_issuer` claim on JWT tokens or the silent truncation of PEM bundles when a script reads only the first line of a secret.
- **Stateful storage and real restores:** handling major upgrades of the CrunchyData Postgres Operator (the move to PostgreSQL 17), verifying the integrity of differential backups on S3 with `pgBackRest` and turning the restore from a manual intervention into a declarative procedure in the manifests.
- **Orchestrating the services around the lab:** wiring up multi-agent memory (first the hand-rolled **Mnemosyne** MCP server, then **Hindsight** on `pgvector`), exposing the internal endpoints on the tailnet safely and making the whole `tazlab-k8s` tree agnostic with respect to the underlying infrastructure.

That investment hit the target: it gave me practical mastery of security, networking and state management in Kubernetes. Precisely because that learning goal had now been reached, though, keeping the infrastructure switched on started to present its bill — literally.

---

## The two reasons for changing course (and the KVM wall)

As long as the cluster ran on the home Mini PC, the only recurring cloud expense was a single external VPS on Hetzner dedicated to Vault. With the hardware incident at the end of October and the failover to Hetzner Cloud, the picture changed all at once.

### 1. Three cloud virtual machines to serve four static sites
To keep the cluster alive on Hetzner I was paying for **three medium-sized cloud virtual machines** (`cx33`): one for Vault (`lushycorp-vm`), one for the Control Plane (`k8s-cp-01`) and one for the Worker (`k8s-wk-01`), plus the two 40 GB Longhorn volumes and two dedicated Load Balancers.

Paying a monthly cost of that order to publicly expose four static sites (blog, wiki, Ambrogio's page and the main portal) plus one small web application (`teaching`) was no longer justifiable. The operational complexity and the fixed expense had become disproportionate to the real load.

### 2. The need for microVMs to isolate the agents
The second reason comes from the lab's own evolution. Over the last few months the focus of TazLab has shifted more and more towards **autonomous AI agents** (such as Ada and the TazPod operating environments) that read repositories, run commands and edit code on their own.

Once agents become operational on the system, the isolation offered by Docker or Podman containers alone — however reinforced by namespaces and **Landlock** sandboxes — shows a precise boundary: all containers share the same kernel as the host. Looking for a tighter level of confinement I started looking at **microVMs**.

> **Deep dive — Containers, VMs and microVMs:** A *container* shares the kernel of the guest operating system, isolating processes and filesystems through *namespaces* and *cgroups*. A traditional *virtual machine* boots its own kernel on fully virtualized hardware, but with high memory consumption and boot times of tens of seconds. A **microVM** (like the ones based on [Firecracker](https://firecracker-microvm.github.io/)) removes the emulation of unnecessary peripherals and boots a dedicated Linux kernel in a few hundred milliseconds, offering hardware isolation through KVM with a minimal memory footprint.

Here, however, I ran into a physical constraint of traditional VPSs: on Hetzner's shared instances **nested virtualization (KVM)** is not available. To have `/dev/kvm` and launch microVMs instead of Docker or Podman containers I would have had to move to dedicated or much higher-tier machines, increasing the expense further instead of reducing it.

### The answer: Fly.io as the new testing ground
**Fly.io** meets exactly both requirements. It is a platform built natively on top of Firecracker microVMs managed by the provider: every workload runs in its own isolated kernel without having to keep a hypervisor of my own up, and the platform can automatically suspend machines when there is no traffic (*scale-to-zero*), drastically cutting costs.

This step comes with a conscious experimentation component too: the configuration I am designing is more elaborate than the bare minimum because I want to understand live how a platform based on microVMs behaves — from the private networks between machines to edge performance, all the way to extreme cost optimization — but with redundancy and a cost clearly lower than a whole Kubernetes cluster.

---

## Phase 1: Migrating the web front (`tazlab-web`) without rewriting anything

The first concrete test concerned the most exposed level but also the most immediate one: taking out of the cluster all the public sites of the `tazlab.net` domain (blog, wiki, `ambrogio.tazlab.net` and `teaching.tazlab.net`).

### The implementation choices: why a single multi-container machine
On Fly.io the instinctive approach would have been to create four separate applications, each with its own Fly Machine and its own address. I evaluated that path and discarded it for three practical reasons:
1. Four independent machines multiply the management points, the certificates and the wake-up windows (*cold start*).
2. The three Hugo sites served by Nginx use very little memory at rest; dedicating three separate VMs to them wastes resources.
3. A single entry point simplifies hostname-based routing and HTTP log observability.

I therefore chose to exploit **multi-container support inside a single Fly Machine** (`tazlab-web`, `shared-cpu-1x` size with 512 MB of RAM in the `fra` region):

- **One `caddy:2-alpine` container in front of everything**, listening on port `:80`, acting as a reverse proxy by `Host` and handling the permanent redirects of the apex (`tazlab.net`, `www.tazlab.net`, `lab.tazlab.net`) towards `blog.tazlab.net`.
- **Three internal Nginx containers** (`tazzo/tazlab-blog`, `tazzo/tazlab-wiki`, `tazzo/tazlab-ambrogio-site`), listening exclusively on `127.0.0.1` on ports `8001`, `8002` and `8003`.
- **One Python/Uvicorn application backend** (`tazzo/tazlab-teaching` on port `8081`), also bound to the local loopback.

Since all the containers inside the same Fly Machine share the loopback network namespace, the internal traffic between Caddy and the four services travels over `127.0.0.1` without crossing external networks or requiring additional meshes.

```toml
app = "tazlab-web"
primary_region = "fra"

machine_config = "machine_config.json"

[http_service]
  internal_port = 80
  force_https = true
  auto_stop_machines = "stop"
  auto_start_machines = true
  min_machines_running = 0

  [[http_service.checks]]
    interval = "30s"
    timeout = "5s"
    grace_period = "15s"
    method = "GET"
    path = "/healthz"

[[vm]]
  size = "shared-cpu-1x"
  memory = "512mb"
```

And in the `Caddyfile` of the `proxy` container, the routing stays essential and readable:

```caddyfile
:80 {
	handle /healthz {
		log_skip
		respond "ok" 200
	}

	@blog_host host blog.tazlab.net
	handle @blog_host {
		reverse_proxy 127.0.0.1:8001
	}

	@blog_redirect host tazlab.net www.tazlab.net lab.tazlab.net
	handle @blog_redirect {
		redir * https://blog.tazlab.net{uri} permanent
	}

	@wiki_host host wiki.tazlab.net
	handle @wiki_host {
		reverse_proxy 127.0.0.1:8002
	}

	@ambrogio_host host ambrogio.tazlab.net
	handle @ambrogio_host {
		reverse_proxy 127.0.0.1:8003
	}

	@teaching_host host teaching.tazlab.net
	handle @teaching_host {
		reverse_proxy 127.0.0.1:8081
	}
}
```

### Scale-to-zero and perimeter protection on Cloudflare
Setting `min_machines_running = 0` with `auto_stop_machines = "stop"` means that, when there are no requests, Fly.io stops the microVM and zeroes CPU/RAM consumption; on the first subsequent HTTP request it starts it again automatically within a couple of seconds.

This mechanism, however, introduces an important operational detail: **if you leave the machine exposed directly to the automatic scanners of the Internet, the bots keep it awake all day long**. From the logs of the first days on Fly the constant noise of scans towards typical WordPress paths, `.env` files or generic scanners was evident.

The solution was to put **Cloudflare** in front of `tazlab-web` in active proxy mode with WAF rules and **Rate Limiting** configured on the `tazlab.net` domain: malicious scans and superfluous automated traffic are blocked at Cloudflare's edge before they even reach the Fly.io proxy, leaving the microVM with legitimate traffic only and allowing it to stay off for most of the day.

### The field test: why nothing broke
The transition of the web front was practically painless. There was no need to rewrite the sites or to modify the GitHub Actions build pipelines: all the images were already available on Docker Hub and configured to receive HTTP traffic behind a reverse proxy. All it took was defining the descriptor of the multi-container machine, checking the behaviour on the temporary endpoints and moving the DNS records on Cloudflare.

---

## The definitive shutdown of the Kubernetes cluster

Once I had verified that all the sites answered steadily from Fly.io, I completed the definitive shutdown of the Kubernetes cluster on Hetzner following a rigorous checklist so as not to leave orphaned data or credentials:

1. **Full audit and safe-keeping of the secrets:** before touching the nodes I extracted from HashiCorp Vault all the static keys that were not yet aligned in `gopass` (the service database credentials, the OAuth secrets of Dex and OAuth2-Proxy, the wildcard certificates, the operational tokens) and I updated the root token in the local encrypted repository, also verifying the restore of the automatic S3 backup of the Vault Raft snapshots.
2. **Verification of the stateful backups:** checked on S3 (`s3://tazlab-storage/pgbackrest/`) the presence of the last valid chain of full backups, differentials and WAL archive for PostgreSQL (`mnemosyne`, `hindsight`, `tazlab`, `grafana`).
3. **Infrastructure teardown:** deleted through the Hetzner API the `k8s-cp-01` and `k8s-wk-01` nodes, the two Longhorn volumes, the two Load Balancers, the private network and the firewall dedicated to the cluster, while keeping only the Vault `lushycorp-vm` running as an archive and support service during the transition.
4. **DNS and network cleanup:** removed from Cloudflare the obsolete records of the cluster (`kube.tazlab.net`, `auth.tazlab.net`, `dex.tazlab.net`) and deleted from Tailscale the 14 offline devices tied to the old ingresses and to the Kubernetes operator.

---

## The roadmap: moving the whole TazLab onto Fly.io

The web front is only the first piece. The goal is to progressively move the whole lab onto Fly.io, one component at a time, checking costs, performance and reliability at every step:

1. **PostgreSQL database:** rebuild the Postgres instance on Fly relying on the `pgBackRest` backups already saved on S3, keeping the continuity of the historical data intact.
2. **Vector memory (`Mnemosyne` / `Hindsight`):** reconnect the vector database and the MCP/API services of the multi-agent memory once the new Postgres is online.
3. **Ada:** move the assistant and its durable engine onto a dedicated microVM, preserving the operational SQLite database and access to the project workspaces.
4. **TazPod:** finally bring my personal development environment onto microVMs too — where I have already started the first trials with a persistent volume on Fly — closing the circle towards a lab entirely based on microVMs.

---

## Conclusions: portability pays twice

Almost a year after the beginning of the Kubernetes adventure and a few weeks after the emergency move from Proxmox to Hetzner, a lesson emerges that goes well beyond the single provider chosen.

1. **The architectural choices made at the start hold up even across a paradigm shift:** designing TazLab around ephemeral, containerized components separated from their own data made two very different migrations possible in a very short time. First it allowed me to move a whole cluster from home to the cloud in two hours; today it allowed me to leave Kubernetes entirely without having to rewrite the applications.
2. **Every technology has a clear useful life:** Kubernetes was an extraordinary tool for turning theory into real experience with production problems. Recognizing when an infrastructure has exhausted its educational role — and having the courage to dismantle it when the costs exceed the value — is part of good engineering as much as knowing how to build it.
3. **No teardown is improvised:** before destroying a cluster, the only real guarantee against silent loss is comparing every active secret with your own encrypted password manager and verifying the readability of the remote backups down to the last WAL.

The Ephemeral Castle does not disappear with Kubernetes: it simply changes shape, moving from three fixed virtual machines to smaller, isolated microVMs that are ready to shut themselves down when they are not needed.
