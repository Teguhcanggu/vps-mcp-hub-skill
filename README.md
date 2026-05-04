# VPS MCP Hub Skill

Self-host your MCP hub on a VPS and connect it to Claude Chat, ChatGPT, and API clients that support remote MCP.

Created by Jiwa Karya Bali as a public, reusable deployment skill for builders who want an end-to-end path from planning to production verification.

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

## Security First

Run the audit script before publishing or sharing:

```bash
bash scripts/audit-public.sh
```

The audit blocks common private markers and secret patterns. It is a guardrail, not a substitute for human review.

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

The public angle is:

```text
VPS MCP Hub by Jiwa Karya Bali
End-to-end self-hosted remote MCP deployment for Claude Chat and ChatGPT.
```

Keep the brand visible, but keep infrastructure details private.
