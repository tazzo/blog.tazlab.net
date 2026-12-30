+++
title = "Vault and gopass: layered secrets for agents that do real work"
date = 2026-12-31T10:00:00+01:00
description = "A hybrid Vault and gopass architecture: L1 L2 L3 levels, per-agent certificates, temporary elevation with a confined issuer, least-privilege networking, and verification with keys locked."
tags = ["agents", "vault", "security", "lab", "architecture"]
author = "Tazzo"
+++

In my lab, agents are not a demo: they run on different machines, with different roles, and to work they need real credentials. Infrastructure tokens, service keys, emergency access. For a long time the system holding all of this together was gopass: GPG-encrypted secrets in a Git repository, keys I unlock by hand when needed.

It worked, but it had a structural flaw. The daily key, which I call Daily, is flat: when it is unlocked in a container, any process in that container can decrypt the whole daily namespace, with no distinction between a trivial secret and a critical one. At rest everything is closed and encrypted, but during the unlock window the blast radius of an error or a compromise is the entire set. With agents working autonomously, that is the weak part of the design, not the encryption.

The obvious alternative, moving everything into HashiCorp Vault, had the opposite flaw: Vault became the single point through which emergency access passes, and if Vault is sealed or unreachable the lab stops exactly when intervention is needed. I did not want to choose between a system that is too flat and one that is too fragile. So I built a hybrid architecture. This article describes the architecture, the threat model, the decisions, and the verification.

![Secret levels](diagram-levels.jpg)

*Increasing levels: permanent access only where the role needs it, temporary tokens for elevation.*

## Three levels, and a part that stays outside

The first job was cataloguing everything: 60 secret paths, one by one, deciding where each one belongs. The result is a division into levels inside a dedicated Vault mount, `tazlab-kv/`, separate from the mount I use for Kubernetes workloads, so that the broad policies of that world can never touch agent credentials.

| Level | Count | Purpose |
|---|---:|---|
| L1, base | 6 | Common operational access for the main agents |
| SVC, service | 4 | Bot and service tokens, isolated by owner |
| L2, intermediate | 12 | Operational secrets for supervised daily work |
| L3, critical | 14 | Infrastructure credentials, split by domain |
| Outside Vault | 24 | gopass only, by choice |

The 24 excluded secrets are the most important part of the design. Vault unseal and root keys, PKI material, private keys of the administration GitHub Apps, offline and rescue material stay outside Vault, in gopass. The reason is simple: Vault cannot be its own key. If one day Vault is sealed, I must be able to reopen it with something that does not depend on Vault. The same applies to the daily GitHub App, which already issues one-hour tokens limited to a list of repositories: exposing its private key inside a static store would cancel exactly the protection that mechanism gives me.

36 of 60 secrets entered Vault. It is not a half migration: it is the boundary I chose.

## Agent identity: certificates, not passwords

Every agent outside the Kubernetes cluster has its own X.509 client certificate, issued by Vault's internal PKI, with a distinct name per role and a 90-day validity. Certificate, private key, and certificate authority are mounted read-only in the container. The agent authenticates to Vault with mutual TLS and receives a short, renewable service token with the minimum policies for its role. There are no static passwords and no permanent personal tokens: identity is the certificate, authorisation is the policy, elevation is the temporary token.

## Whoever issues the token cannot read the secret

The core of the system is the separation between whoever grants temporary access and whoever uses it. Permanent access is differentiated by role: the Supervisor has permanent L1 and L2, the Custodian only permanent L1 and receives a temporary token for L2. L3 is always temporary for both. When elevation is needed, a dedicated external agent, running on Google Cloud and shutting down by itself when idle, issues a temporary token. I wake it by hand, every time. That manual wake-up is not friction to eliminate: it is the operational gate that makes elevation a deliberate act.

The issuer is confined by Vault policies. It can create tokens only for predefined, approved roles, deposit them in the recipient agent's delivery mailbox, and revoke what it issued. It cannot read any L1, L2, L3, or service secret, cannot write new policies, cannot modify roles. If it could do even one of those things, it could build for itself the access it lacks. The rule summarising the design is: whoever issues does not read.

The issued token lives at most one hour, is not renewable, and survives revocation of the parent token, so I can close the issuer session immediately without interrupting work in progress. Delivery uses a single-use wrapper: the recipient picks it up from its mailbox, deletes the mailbox so no previous versions remain, and only then opens the wrapper in memory. A second opening attempt is refused. Every step is recorded by Vault audit, which I required to be active before any issuance: without audit, a system like this is not verifiable, only plausible.

![Temporary elevation](diagram-elevation.jpg)

*Temporary delivery: the issuer deposits a single-use wrapper in the recipient agent's mailbox, but cannot read any level.*

One limit remains, and I state it openly: between token creation and delivery, the issuer briefly handles the wrapper reference. The protections are mandatory audit, the wrapper's short life, and single-use opening, which makes abuse detectable. Trust in the issuing machine therefore remains a real element of the system, reduced but not eliminated.

## Decisions taken against the recommendation

Two choices go against the most prudent option on paper, and I took them consciously.

The first: GPG keys remain on the main agents' machines, encrypted and closed. The recommendation was to remove them, to reduce surface. I decided to keep them as a complete emergency path: if Vault is unreachable, I unlock by hand and recover everything. The price is that the unlock window still exists; the benefit is that the lab has no single point of failure for rescue access.

The second concerns automatic synchronisation of the encrypted secrets repository. The recommendation was read-only from containers, with manual push. I chose read and write, with automatic push. In normal operation the system uses Vault, the repository is only the emergency copy, it contains encrypted data and is self-consistent. Manual-push friction, in a home lab, would produce stale copies exactly when they are needed.

That choice required serious compensation, because GitHub's free plan does not allow branch protection on a private repository. So I added two independent controls: a wrapper that accepts only expected changes to encrypted files and refuses everything else, deletions and renames included, and an immutable backup of the repository on object storage with a 365-day lock, verified by restore and integrity checks.

## Failing explicitly

The first two consumers moved to the new system, the lab's main agent and the helper generating signed addresses for file exchange, now read only from Vault. If Vault is sealed or unreachable, they fail explicitly and signal the problem. There is no silent fallback to gopass.

It is an availability choice, with a declared cost: a sealed Vault stops those services until I intervene. I consider it the right choice because silent fallback hides exactly the failures I want to see, and because the manual emergency path exists and is in my hands.

## Verification: locked keys, real work

A security architecture described without evidence is an opinion. Final verification was done under the conditions that matter: GPG keys really locked, no fallback available, real work to do.

The main agent read from Vault all seven secrets of its level and its interface passed visual checks on desktop and phone. The supervisor obtained from Vault the credential to query the cluster and found 25 pods in 12 namespaces, all in a regular state. The file-exchange helper generated a valid signed address and downloaded the test file, while the credential that by choice remains only in gopass failed, as it should, because the key was locked. In the logs, no value leakage.

Added to this are negative tests: thirteen out-of-perimeter access attempts by the issuer, all refused; cross-domain critical accesses refused; reuse of an already opened wrapper refused; at the end of every elevation, verification that no residual token remains. And an independent review, by an agent that had not written the system and worked read-only, found and closed real problems before production.

## Network: every actor sees only what it must see

Vault levels are not the only boundary. The private network was also reconfigured with the same least-privilege principle: every actor has its own identity and access rules, and reaches only the services its role needs.

In practice: unused devices were removed, the agents group was restricted, the external Muse agent reaches only the lab chat and file exchange, the reports portal is reachable only from the private network and not from outside, Vault is not exposed on the Internet and does not accept connections from those who must not reach it. Rules are verified with negative tests: an unauthorised path must fail, not merely be absent from documentation.

This tightens the design on two independent planes. If a Vault policy were too broad, the network would still limit who can reach Vault. If a network rule were too broad, Vault policies and short tokens would still limit what can be read. Neither boundary, alone, has to hold the whole system.

## What remains open

I do not present this work as closed in every detail. Secrets in Vault are still static: a token already read remains valid until expiry, and dynamic engines generating disposable credentials for databases and cloud are a next step. The cluster administration credential was split into a daily operational role and a critical temporary-elevation role, but the old credential remains in the encrypted repository history: I accepted that risk in documented form, with immutable backup as compensation, pending a complete rotation.

The lesson is that in an agent lab, secret management is not a configuration detail, it is part of the governance architecture. Clear levels, short deliberate elevations, separation between whoever grants and whoever uses, emergency always possible but always explicit, and tests done under real conditions, with keys locked.
