+++
title = "PostgreSQL outside the cluster: the database does not need an orchestrator"
date = 2026-12-19T10:00:00+01:00
description = "In the old cluster PostgreSQL ran with the Crunchy PGO operator and PITR backups to S3. On the new single machine it runs in Docker outside K3s, with pgBackRest for continuous backups and point-in-time recovery: the guarantee lives in the tool, not in the orchestrator."
tags = ["postgresql", "kubernetes", "docker", "backup", "infrastructure"]
author = "Tazzo"
+++

In the lab's Kubernetes cluster PostgreSQL was a first-class citizen: Crunchy PGO operator, instances declared in Git, PITR backups to S3, pgAdmin, secrets injected from Vault. It was the right thing to learn, and for a year it worked. But when in December I redesigned the lab around a single machine, with the websites on single-node K3s and the agents in Docker, I had to decide where the database goes. The answer was: outside the cluster, in a Docker container on the same machine, reachable only from the private network.

## Why outside

A database is a stateful service, with a long lifecycle and data that must outlive everything else. Kubernetes is excellent at replacing stateless pods; with state, on a single node, it only adds layers: operator, volumes, secrets, orchestrated backups. Every layer is one more thing that can break at the exact moment the database is needed.

Outside the cluster, PostgreSQL is a container with a volume, a port on the private network and a name in the tailnet. I upgrade it when I decide, restart it in seconds, and if K3s is under maintenance the database stays up for the agents that use it. The separation is the same one I applied to the rest of the platform: inside the cluster what is declarative and replaceable, outside what is stateful and personal.

## Who uses it

The database is a shared resource of the machine, not of a single workload. The agents in Docker reach it over the private network, and the services inside K3s see it as an external service declared in the manifests: from a pod's point of view, PostgreSQL is a stable address with a name, and it does not matter whether it runs inside or outside. This is the part I care about: the contract is the address and the protocol, not the place where the process runs. If tomorrow the database moves to another machine, I change one record and the manifests do not notice.

## Backups and PITR outside too

The most valuable part of the operator's complexity was continuous backups with point-in-time recovery. I do not want to lose that guarantee, and it does not depend on the orchestrator: it depends on a periodic base backup and continuous WAL archiving off the machine. Outside the cluster, pgBackRest does it, installed in the same image as the database because PostgreSQL is the one calling it for every completed WAL segment.

The configuration is small. PostgreSQL archives every segment with `archive_command = 'pgbackrest --stanza=main archive-push %p'` and a sixty-second `archive_timeout`, so even on a quiet database I lose at most one minute of writes. pgBackRest uploads to S3 asynchronously, encrypting client-side with AES-256: only encrypted data reaches the bucket. Full and differential backups run from cron, and retention expires on its own the WAL older than the oldest backup kept. Point-in-time recovery is one command, `pgbackrest restore --type=time`, which replays the WAL up to the chosen second — for example the minute before a bad migration.

Two cautions remain. If archiving fails, PostgreSQL piles up WAL on disk until it fills: it must be monitored, it is the classic incident of this setup. And a backup that has never been restored is a hope, not a backup: an automatic, periodic restore drill in a throwaway container is part of the system, not an extra. Alongside it, a weekly logical dump remains the portable escape hatch across major versions.

## The point

This is not a criticism of PostgreSQL on Kubernetes: on a real cluster, with several nodes and a team, the operator is the right choice. It is a matter of proportion. On a single machine, the database works better as a simple, stable service outside the orchestrator, and the cluster stays light for what it does well: declaring and replacing stateless applications.
