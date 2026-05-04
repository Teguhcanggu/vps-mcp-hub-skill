# Phase 4 - Deploy and Register

Goal: run the MCP server and expose it through the remote MCP hub.

## Pattern A - Streamable HTTP Sidecar

Use this for custom MCP servers.

Compose shape:

```yaml
services:
  <mcp-name>:
    container_name: <mcp-name>-mcp
    image: ghcr.io/<owner>/<mcp-name>-mcp:sha-<short>
    pull_policy: missing
    env_file:
      - <mcp-name>.env
    restart: unless-stopped
    networks:
      - mcp-hub-internal
    labels:
      - "traefik.enable=false"

networks:
  mcp-hub-internal:
    external: true
```

Key constraints:

- image is pinned, never `latest`
- only internal hub network is attached
- no host ports are exposed by default
- reverse proxy discovery is disabled for private sidecars
- secrets are provided at runtime

Deploy:

```bash
scp <mcp-name>.docker-compose.yml <ssh-alias>:/opt/mcp-hub/
ssh <ssh-alias> "
cd /opt/mcp-hub
docker compose --env-file <mcp-name>.env -f <mcp-name>.docker-compose.yml up -d
sleep 20
docker compose -f <mcp-name>.docker-compose.yml ps
docker logs <mcp-name>-mcp --tail 30
"
```

Verify internal reachability from the hub container:

```bash
ssh <ssh-alias> "
docker exec <hub-container-name> sh -c 'wget -S --spider http://<mcp-name>-mcp:8080/mcp 2>&1 | grep HTTP'
"
```

For many MCP Streamable HTTP servers, `405 Method Not Allowed` for a GET request is acceptable because the endpoint exists and expects MCP POST requests.

## Pattern B - STDIO Registration

Use this for pinned public packages that the hub can launch directly.

Hub registration shape:

```json
{
  "name": "<mcp-name>",
  "type": "STDIO",
  "command": "npx",
  "args": ["-y", "<package-name>@<pinned-version>"],
  "env": {
    "<ENV_VAR_NAME>": "<loaded-securely-at-runtime>"
  },
  "description": "<short public-safe description>"
}
```

Do not store secret values in public configuration examples.

## Hub Registration

Every hub has different APIs. Fill in the correct command for your hub.

Generic registration data:

```text
name: <mcp-name>
transport: STDIO | STREAMABLE_HTTP | SSE
url: http://<mcp-name>-mcp:8080/mcp
namespace: <namespace-id-or-name>
auth: enabled
description: <public-safe summary with pinned version>
```

If using a MetaMCP-like tRPC API, keep the script private because login paths, UUIDs, and cookies can reveal deployment details.

## Attach To Namespace Or Endpoint

Attach only after registration succeeds.

```text
namespace: <namespace-id-or-name>
mcpServerIds:
  - <existing-mcp-id>
  - <new-mcp-id>
```

Use the hub UI or a private script. Do not publish real IDs.

## Output

Report:

```text
Container: up/failed/not-needed
Internal URL: http://<mcp-name>-mcp:8080/mcp
Hub registration: created/updated
Namespace attach: complete/pending
Auth mode: bearer/oauth/other
```

## Stop Conditions

Stop if:

- the sidecar needs public ports without auth
- the hub cannot reach the sidecar
- registration requires pasting secrets into chat
- the new server can access unrelated internal networks
- the namespace update would remove existing servers
