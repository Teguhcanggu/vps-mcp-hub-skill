# Phase 1 - Pre-flight and MCP Type Decision

Goal: understand the MCP source, deployment type, risk, secrets, and VPS readiness before touching production.

## Decision Tree

```text
MCP source?
├── Public npm package
│   └── Type: STDIO registered in the hub
│       Skip source prep unless you need a wrapper
│
├── Custom Python/FastMCP repository
│   └── Type: Streamable HTTP sidecar
│       Prepare serve_http.py, Dockerfile, and image build
│
├── Custom Node.js/TypeScript repository
│   └── Type: Streamable HTTP sidecar or HTTP server
│       Prepare a Dockerfile and HTTP transport
│
└── Upstream fork
    └── Treat as custom source
        Pin the fork commit and document changes
```

## Questions To Ask

- What is the MCP name?
- Is the source a public package, private repo, fork, or custom codebase?
- Which transport will production use: STDIO, Streamable HTTP, or SSE?
- What exact version is pinned?
- What env var names are required?
- Which tools are read-only, write-capable, publish-capable, or destructive?
- Which AI clients need access: Claude Chat, ChatGPT, API client, or another MCP client?
- Does the deployment need OAuth, bearer auth, IP allowlists, or all of them?

Do not ask the user to paste secret values into chat.

## Risk Class

Use a simple risk policy per tool.

| Pattern | Risk | Default |
|---|---:|---|
| `list_*`, `get_*`, `search`, `fetch`, `whoami` | L0/L1 | allow after review |
| `generate_*`, `draft_*`, `preview_*` | L2 | allow when output is staged |
| `create_*`, `update_*`, `write_*` | L3 | require approval |
| `send_*`, `post_*`, `publish_*`, `deploy_*` | L4 | explicit approval and policy |
| `delete_*`, `force_*`, `transfer_*`, payment actions | L5 | block by default |

## VPS Health Checks

Set local variables first.

```bash
export SSH_ALIAS="<ssh-alias>"
export HUB_BASE_URL="https://mcp.example.com"
export HUB_CONTAINER="<hub-container-name>"
export HUB_HEALTH_PATH="/health"
```

Run read-only checks.

```bash
ssh "$SSH_ALIAS" "docker ps --filter name=$HUB_CONTAINER --format '{{.Names}} {{.Status}}'"
curl -fsS "$HUB_BASE_URL$HUB_HEALTH_PATH"
ssh "$SSH_ALIAS" "free -h | sed -n '1,2p'"
ssh "$SSH_ALIAS" "df -h /"
```

If your VPS also runs other production services, record their baseline state before deployment.

```bash
ssh "$SSH_ALIAS" "docker ps --format '{{.Names}} {{.Status}}' | sort"
```

Do not restart unrelated containers during pre-flight.

## Hub Auth Check

Use the hub's documented login method. The example below intentionally uses placeholders.

```bash
export HUB_ADMIN_EMAIL="<admin-email>"
export HUB_PASSWORD_FILE="$HOME/.secure/mcp-hub-password"

HUB_ADMIN_PASSWORD="$(tr -d '\r\n' < "$HUB_PASSWORD_FILE")"
curl -fsS -c /tmp/mcp-hub-cookies.txt \
  -X POST \
  -H "Content-Type: application/json" \
  -d "$(python3 -c 'import json, os; print(json.dumps({"email": os.environ["HUB_ADMIN_EMAIL"], "password": os.environ["HUB_ADMIN_PASSWORD"]}))')" \
  "$HUB_BASE_URL/<hub-login-path>" >/dev/null
```

If your shell cannot safely build JSON without echoing values, use a short local script that writes no logs.

## Phase Output

Report this summary to the user:

```text
MCP name: <name>
Source: <package-or-repo>
Runtime type: STDIO | STREAMABLE_HTTP | SSE
Pinned version: <version-or-sha>
Image: ghcr.io/<owner>/<image>:sha-<short> or <not-needed>
Risk classes: <summary>
Secret env names: <names-only>
Phase 2 needed: yes/no
Phase 3 needed: yes/no
Expected tool count: <number-or-unknown>
VPS headroom: ok/not-ok
Client targets: Claude Chat, ChatGPT, API, other
```

## Stop Conditions

Stop and get approval if:

- a tool can write, publish, deploy, delete, transfer money, or send messages
- the server requires broad credentials
- RAM or disk headroom is low
- the MCP requires changing unrelated production services
- the source cannot be pinned
- the remote endpoint cannot be protected with auth
