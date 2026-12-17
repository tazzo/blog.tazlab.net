+++
title = "About me"
date = 2025-12-20T12:00:00Z
description = "Roberto Tazzoli: physicist, former back-end programmer, mathematics and physics teacher, now focused on platform engineering and AI agents in production."
tags = ["biography", "physics", "computing", "ai", "kubernetes"]
author = "Tazzo"
showAuthor = false
showDate = false
showReadingTime = false
showPagination = false
+++

I am Roberto Tazzoli. I hold a degree in Physics and I have worked as a back-end programmer, as a researcher in artificial intelligence for medical diagnostics and, since 2013, as a mathematics and physics teacher in Mantua. In recent years my free time has returned to computing with full-time intensity: cloud-native infrastructure, AI agents and the systems needed to make them work reliably.

On this blog I document that work. The articles describe real problems from my lab, the choices I made and the results, in chronological order for over a year.

## Education and early work

I graduated in Physics from the University of Bologna with full marks (110/110), in the electronic, cybernetic and artificial intelligence track. My thesis concerned Support Vector Machines applied to early tumour detection in radiographic images, with algorithms written in C and C++ and a Java interface.

After graduating I worked as a research fellow in Bologna on artificial intelligence systems for medical diagnostics. I then earned a Master's degree in Information Technology at CEFRIEL, Politecnico di Milano.

From 2003 to 2007 I worked in Milan as a back-end analyst developer at Objectway, for clients such as ING Bank and H3G. From 2007 to 2011 I worked freelance in Bologna, designing and developing web portals.

## Teaching

Since September 2013 I have taught mathematics and physics at a secondary school in Mantua. Alongside teaching, I look after the school's IT infrastructure and run training on the use of artificial intelligence for students and staff.

Teaching gave me a skill I also use in technical work: explaining complex systems clearly, distinguishing what is essential from what is detail.

## TazLab

TazLab is the platform I built and have run since 2025. It started as a home lab and became real infrastructure, with public services, backups, monitoring and verified recovery procedures.

I have worked with Kubernetes on Talos Linux, GitOps with Flux CD, Terraform and Terragrunt, HashiCorp Vault, mTLS certificates, Tailscale and observability with Prometheus and Grafana. The infrastructure moved from home hardware to cloud machines and, when hardware failed or needs changed, I migrated the services to new structures. I build declarative infrastructure with infrastructure as code, designed to be rebuilt quickly and repeatably: that is how I run cloud systems, with verified backup and recovery procedures. Every step is documented in the articles on this blog.

## Ada and AI agents

The project I work on today is Ada, an AI agent orchestrator developed in TypeScript on Pi Durable, a library for durable agents that keep their state and resume work after a restart.

The first model was a permanent team of agents: it consumed too many resources and got stuck often. I replaced it with a single coordinating agent that delegates to temporary workers with a defined scope and deadline. The operating rules came from problems met in production and are described in the articles dedicated to Ada.

I work routinely with coding agents, critically, both for code and for infrastructure management. The decisions remain mine: the agents execute, I define objectives, constraints and verification criteria.

## Today

My main interest is bringing AI technologies into companies and building the structures that let them be used and scaled reliably: platform engineering, DevOps, MLOps and agentic automation, across industry and services in general, including areas such as logistics and healthcare.

My [CV](/cv/) summarises experience and skills. The articles on this blog are their detailed documentation.
