# VPS MCP Hub Skill

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Public Safe](https://img.shields.io/badge/public--safe-audited-blue)](scripts/audit-public.sh)
[![MCP](https://img.shields.io/badge/MCP-remote%20hub-black)](https://modelcontextprotocol.io/)

**VPS MCP Hub by Jiwa Karya Bali** is a public, reusable skill for builders who want to self-host remote MCP servers on a VPS and connect them to Claude Chat, ChatGPT, and API clients that support remote MCP.

It turns a messy production workflow into a repeatable path:

```text
Plan -> Secure secrets -> Deploy sidecar -> Register hub -> Verify tools -> Connect AI clients -> Monitor rollback
```

Built for practical operators, solo builders, and small teams who want ownership of their AI tool infrastructure without leaking private deployment details.

## Why This Exists

Most MCP examples stop at local development or a single hosted provider. This skill focuses on the middle ground many real teams need:

- self-hosted VPS control
- remote MCP access over HTTPS
- Docker sidecar deployment
- secret hygiene
- production verification
- Claude Chat and ChatGPT readiness
- rollback and monitoring

The goal is simple: make remote MCP deployment boring, auditable, and repeatable.

## What This Is

This repository contains a public-safe skill for deploying MCP servers to a VPS-backed remote MCP hub.

It covers:

- pre-flight checks and risk classification
- custom MCP source preparation
- Docker sidecar deployment
- secret handling without leaking values
- MCP hub registration
- tools/list verification
- Claude Chat and ChatGPT connection guidance
- rollback and monitoring

## Architecture

```mermaid
flowchart LR
    A["MCP source"] --> B{"Runtime type"}
    B --> C["STDIO package registered in hub"]
    B --> D["Streamable HTTP Docker sidecar"]
    C --> E["Remote MCP hub"]
    D --> E
    E --> F["HTTPS endpoint"]
    F --> G["Claude Chat custom connector"]
    F --> H["ChatGPT remote MCP connector or API"]
    F --> I["Other remote MCP clients"]
```

## Good Fit

Use this when you want to:

- publish internal tools to AI clients through a controlled remote MCP endpoint
- move from local MCP servers to internet-reachable remote MCP
- deploy custom FastMCP/Python servers as sidecars
- register pinned public npm MCP servers through a hub
- build a repeatable deployment runbook with rollback
- share a clean public skill without exposing your own infrastructure

## What This Is Not

This is not an official Claude, Anthropic, OpenAI, ChatGPT, or MetaMCP product.

This repo does not contain:

- private domains
- private VPS hostnames
- API keys or tokens
- real OAuth credentials
- private repo paths
- production UUIDs
- customer or business data

## Install As A Skill

Copy this folder into your Claude or agent skills directory and restart the client if required by your environment.

Example:

```bash
cp -R vps-mcp-hub-skill ~/.claude/skills/vps-mcp-hub
```

Then ask:

```text
Use the vps-mcp-hub skill to plan deploying this MCP server to my VPS hub.
```

## Quick Start

1. Read `SKILL.md`.
2. Pick your MCP source: public package or custom repo.
3. Follow `references/01-precheck.md`.
4. Use templates from `assets/` if you need a Docker sidecar.
5. Keep secrets outside git and chat.
6. Run the audit before sharing:

```bash
bash scripts/audit-public.sh
```

## Recommended Workflow

1. Classify the MCP source and risk level.
2. Decide whether it runs as STDIO through the hub or as a Streamable HTTP sidecar.
3. Pin the version.
4. Load secrets outside chat.
5. Deploy with Docker Compose or register a pinned public package.
6. Verify using MCP initialize, tools/list, and a read-only smoke call.
7. Connect Claude Chat or ChatGPT where remote MCP is available.
8. Document rollback and monitor stability.

## Client Compatibility

Remote MCP support changes over time. Treat the current platform docs as the source of truth.

- Claude supports custom connectors using remote MCP in supported plans and environments.
- ChatGPT supports remote MCP through connectors, developer mode, deep research, or API integrations where available.
- Other MCP clients may work if they support HTTP transports and your auth model.

Useful official docs:

- [Claude custom connectors using remote MCP](https://support.anthropic.com/en/articles/11175166-getting-started-with-custom-integrations-using-remote-mcp)
- [OpenAI MCP guide](https://platform.openai.com/docs/mcp/)
- [ChatGPT developer mode](https://platform.openai.com/docs/guides/developer-mode)

## Security First

Run the audit script before publishing or sharing:

```bash
bash scripts/audit-public.sh
```

The audit blocks common private markers and secret patterns. It is a guardrail, not a substitute for human review.

Security defaults:

- no real credentials in examples
- no private domains or hostnames
- no real namespace IDs or user IDs
- no production UUIDs
- no customer data
- no local machine paths
- no `.env` files committed

## Repository Structure

```text
SKILL.md
README.md
SECURITY.md
LICENSE
.gitignore
assets/
references/
scripts/
examples/
```

## Personal Branding

Public positioning:

```text
VPS MCP Hub by Jiwa Karya Bali
End-to-end self-hosted remote MCP deployment for Claude Chat and ChatGPT.
```

This repo is intentionally branded but not private. The brand signal is the operational taste: careful planning, clean safety boundaries, and a field-tested deployment flow that other builders can adapt.
