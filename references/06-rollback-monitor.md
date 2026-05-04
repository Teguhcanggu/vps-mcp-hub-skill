# Phase 7 and 8 - Documentation, Rollback, and Monitoring

Goal: make the deployment reproducible and reversible.

## Private Deployment Record

Store this in a private operations repo, not in this public skill repo.

```yaml
mcp_name: <mcp-name>
source: <repo-or-package>
runtime_type: STDIO | STREAMABLE_HTTP | SSE
pinned_version: <version-or-sha>
image: ghcr.io/<owner>/<image>:sha-<short>
hub_endpoint: <private-or-public-endpoint-reference>
namespace: <namespace-name-or-id>
secret_refs:
  - <env-var-name-only>
risk_class: <L0-L5-summary>
tool_allowlist:
  - <mcp-name>__<tool-name>
deployed_at: <YYYY-MM-DD>
rollback: <short-plan>
```

## Pre-Commit Audit

Run an audit before committing private operations changes:

```bash
bash scripts/audit-public.sh
```

Use a dedicated scanner such as gitleaks or trufflehog if available.

## Soft Rollback

Detach the MCP from the public endpoint or namespace, but keep the container for investigation.

```text
namespace: <namespace-id-or-name>
mcpServerIds:
  - <existing-mcp-id-1>
  - <existing-mcp-id-2>
```

Use the hub UI or private admin script. Do not publish real IDs.

## Hard Rollback

Stop and remove the sidecar:

```bash
ssh <ssh-alias> "
cd /opt/mcp-hub
docker compose -f <mcp-name>.docker-compose.yml down
"
```

Then delete the hub registration through your hub UI or private admin script.

## Full Cleanup

Only after confirming no users depend on the server:

```bash
ssh <ssh-alias> "
cd /opt/mcp-hub
docker compose -f <mcp-name>.docker-compose.yml down -v
rm -f <mcp-name>.docker-compose.yml <mcp-name>.env
docker rmi ghcr.io/<owner>/<mcp-name>-mcp:sha-<short> || true
"
```

Delete or rotate provider credentials if they were created only for this MCP.

## Monitoring

Minimum checks:

```bash
ssh <ssh-alias> "
docker ps --format '{{.Names}} {{.Status}}' | sort
docker inspect <mcp-name>-mcp --format 'restart_count={{.RestartCount}}'
docker logs --since 24h <hub-container-name> 2>&1 | grep -i '<mcp-name>' | tail -20
"
```

Daily checks:

- container restart count
- hub auth errors
- tools/list count
- failed upstream API calls
- disk and memory headroom
- certificate expiry
- unexpected public port exposure

## Soak Gate

Wait before adding high-risk tools or the next deployment wave.

Recommended 7-day gate:

- no unexpected restarts
- no critical hub errors
- no auth loop
- tools/list is stable
- memory and disk headroom are stable
- no user reports of missing tools

## Common Issues

### Client Does Not Show New Tools

Possible cause: client-side or hub-side cache.

Fix:

- touch-update endpoint metadata in the hub
- reconnect the client connector
- rerun tools/list server-side

### Container Restart Loop

Check:

```bash
ssh <ssh-alias> "docker logs <mcp-name>-mcp --tail 80"
```

Common causes:

- missing env var
- import path error
- dependency mismatch
- wrong command
- image built for the wrong architecture

### Hub Cannot Reach Sidecar

Check network attachment:

```bash
ssh <ssh-alias> "
docker inspect <mcp-name>-mcp --format '{{range \$k,\$v := .NetworkSettings.Networks}}{{\$k}} {{end}}'
"
```

The internal hub network must be listed.

### Upstream Provider Unauthorized

Check without exposing values:

- env var names exist in the container
- credential was rotated correctly
- clock/NTP is correct for signed APIs
- provider account still has the required permission

Do not print secret values while debugging.
