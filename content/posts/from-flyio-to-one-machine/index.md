+++
title = "From Fly.io to a single machine: the web never sleeps"
date = 2026-12-13T10:00:00+01:00
description = "I moved my public sites to Fly.io to pay by the second, but crawlers and bots kept the machine on more than half the time. The return to a single Hetzner cx33 VM, rebuilt with no downtime even though it was out of stock."
tags = ["fly.io", "hetzner", "cloudflare", "infrastructure", "bots"]
author = "Tazzo"
+++

## The promise: pay by the second

On 8 December I moved my five public sites — blog, wiki, and the Ambrogio, teaching and Halloween pages — from the Kubernetes cluster on Hetzner to Fly.io, and powered the cluster off. Fly.io's promise is simple: machines are billed by the second, they stop when nobody visits and start again on the first request.

```toml
app = "tazlab-web"
primary_region = "fra"

[http_service]
  auto_stop_machines = true
  auto_start_machines = true
  min_machines_running = 0
```

For static sites with little traffic it looked like the obvious choice: no server running twenty-four hours a day to serve a few pages.

## The measurement: the machine does not sleep

The problem is that the web is not only visitors. I extracted the Fly machine events from 7 to 13 December: 3,576 events, 588 on/off cycles. Before public DNS pointed at the machine, it was on 3.9% of the time, only for my tests. In production, from 8 to 13 December, it was on 53.5% of the time, with 576 wakeups and a median session of 6 minutes and 49 seconds.

![Daily uptime percentage of the Fly.io machine and number of wakeups](flyio-uptime-daily-en.png)

The Fly proxy stops the machine after about five minutes without requests, but external crawlers — `meta-webindexer`, `DuckDuckBot` and the others — hit the public domains every thirty to sixty seconds and wake it immediately. At night too: on 12 December at three in the morning the machine was on for 46 minutes in one hour, woken eight times.

![Hour-by-hour activity in the last 48 hours on Fly.io](flyio-last-48h-hourly-en.png)

## The attempt: filtering with Cloudflare

I tried to fix it by putting Cloudflare in front as a proxy, instead of direct DNS. I wrote five WAF bot rules, plus rate limiting and cache bypass where needed: aggressive, purposeless user agents blocked, scans of non-existent paths blocked, requests repeated too closely blocked; institutional crawlers and the ones that must pass, such as search engines, let through, because a site that blocks everything disappears from the indexes.

The first filtering attempts had worked poorly: we were still around 85% uptime. Tightening the rules brought it down, but never below 40%: legitimate traffic from good bots alone is enough to keep the machine awake. The theoretical saving of pay-by-the-second, in my case, did not exist: automated traffic is the norm, not the exception.

## The decision: a single machine

I decided to go back to a single Hetzner virtual machine, a cx33, for web and services together: fixed price, predictable behaviour, one thing to manage, with Docker, Ansible and Terraform describing everything. Fly.io became a stepping stone, not the destination.

One practical problem remained: the cx33 had been out of stock for days, with an automatic hourly check finding no availability. I could not rent a second one to build the clean copy of the restructured machine and then swap roles, as I would normally have done. And the one I already had, I did not want to lose: deleting it, I could not have got it back.

## The jumps: rebuilding with no downtime

I rented a larger temporary machine, a cpx22, and replicated the whole new structure there: the configuration is code, idempotent Ansible and Docker, so the same recipe that would have built the cx33 built the temporary machine, and there I validated it in full, services included. Before touching the cx33 I took a Restic snapshot on Cloudflare R2, so I could go back. Then, from the temporary machine, I issued the command to rebuild the cx33 from scratch with the same recipe, keeping public services up during the transition. Once the rebuild was verified, I moved traffic to the cx33 and deleted the temporary machine.

The services never went down, and in the end I kept the only cx33 I had, restructured. It is the same philosophy as the rest of the lab: if the machine can be rebuilt from code idempotently, moving and rebuilding are operations, not traumas. And when traffic never sleeps, the fixed price of a simple machine beats the per-second price of a platform that wakes up at every bot.
