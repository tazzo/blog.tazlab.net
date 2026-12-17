+++
title = "CV"
date = 2026-09-29T09:00:00Z
description = "Roberto Tazzoli's CV: platform engineering, AI infrastructure and teaching."
author = "Tazzo"
showAuthor = false
showDate = false
showReadingTime = false
showPagination = false
+++

- Email: [roberto.tazzoli@gmail.com](mailto:roberto.tazzoli@gmail.com)
- Location: Borgo Virgilio (MN), Italy
- Website: [www.tazlab.net](https://www.tazlab.net/)
- Blog: [blog.tazlab.net](https://blog.tazlab.net/)
- GitHub: [tazzo](https://github.com/tazzo)
- LinkedIn: [roberto-tazzoli](https://www.linkedin.com/in/roberto-tazzoli)

## Profile

Physicist and former back-end programmer, mathematics and physics teacher since 2013. In recent years my free time has returned to computing with full-time intensity: I built and run a personal cloud-native platform and an AI agent orchestrator in production. My main interest is bringing AI technologies into companies and building the structures to use and scale them reliably: platform engineering, DevOps, MLOps and agentic automation.

## Projects

### Ada — AI agent orchestrator

Personal project, since October 2026. Multi-agent orchestrator developed in TypeScript with the Pi Durable library on the Pi Agent framework: durable agents with checkpointing and resume after crashes and restarts.

- A single, deliberately lean coordinating agent that does not do the work itself and delegates to temporary workers with a defined scope and deadline.
- Written mandates, verified rather than declared outcomes, limits on repeated loops, recorded renunciations: rules born from real production problems.
- In production since December 2026 as the coordination service for my work agents.

### TazLab — cloud-native and AI engineering platform

Personal project, since August 2025. Self-hosted platform evolved from a home server to hybrid infrastructure with public services, documented article by article on [blog.tazlab.net](https://blog.tazlab.net).

- Kubernetes on Talos Linux with GitOps (Flux CD), Terraform/Terragrunt, Helm, GitHub Actions.
- HashiCorp Vault, PKI, mTLS certificates with automatic rotation, Tailscale, Dex/OIDC, cert-manager.
- Observability with Prometheus and Grafana; backups and verified recovery procedures, including the full migration of public services to a Hetzner cloud machine in December 2026.
- PostgreSQL with pgvector, MCP protocol, LLM and agent operations in personal production.

### Ambrogio — agent runtime

Personal project, since January 2026. Headless runtime for AI agents with ACP protocol, sandboxing and task traceability.

## Work experience

### Mathematics and physics teacher — Mantua, Italy

September 2013 – present

- Teaching mathematics and physics in secondary schools.
- Administration of the school's IT infrastructure: website, electronic register, Google Workspace.
- Training on the use of artificial intelligence for students and staff.

### Programmer, freelance — Bologna, Italy

November 2007 – April 2011

- Design and development of complete web portals, dynamic front-ends and administration interfaces.
- Technologies: JavaScript, HTML, XML, Python, JSP, Servlet, SQL databases.

### Back-end analyst developer, Objectway — Milan, Italy

November 2003 – November 2007

- Back-end development in a team for ING Bank (Conto Arancio) and H3G: home banking modules, web configuration interfaces, notification systems.
- Technologies: Java, JavaBeans, SQL databases.

### Research fellow, University of Bologna — Bologna, Italy

September 2001 – November 2002

- Artificial intelligence systems for medical diagnostics: neural networks, genetic algorithms and Support Vector Machines for mammographic images and DNA microarray data.
- Technologies: C, C++, Java.

## Education

- **SSIS Bologna** — Teaching qualification in mathematics and physics, 2007–2009.
- **CEFRIEL, Politecnico di Milano** — Master's in Information Technology, 2003–2004.
- **University of Bologna** — Degree in Physics, 110/110, electronic, cybernetic and artificial intelligence track, 1995–2001.

## Technical skills

- **Platform and cloud-native:** Kubernetes (Talos Linux), Docker/Podman, Helm, Flux CD, Terraform/Terragrunt, GitHub Actions, Prometheus, Grafana.
- **AI engineering:** AI agent orchestration, durable agents, MCP, PostgreSQL with pgvector, LLM operations.
- **Security:** HashiCorp Vault, PKI, mTLS, Tailscale, Dex/OIDC, cert-manager.
- **Development:** Go, Python, Bash, TypeScript; Java and C/C++ from earlier experience.
- **Cloud:** Hetzner (in production), AWS, Google Cloud, Cloudflare, Oracle Cloud.
- **Coding agents:** routine, critical use, for code and infrastructure management.

## Languages

- **Italian:** native.
- **English:** excellent written and listening comprehension, including technical material; spoken expression less fluent due to limited use in recent years.
