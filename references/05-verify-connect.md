# Phase 5 and 6 - Verify and Connect Clients

Goal: prove the remote MCP works before asking users to rely on it.

## Server-Side Verification

Use a temporary token from your hub, then revoke it after testing.

Set placeholders:

```bash
export HUB_BASE_URL="https://mcp.example.com"
export MCP_ENDPOINT_URL="$HUB_BASE_URL/<remote-mcp-path>"
export TEMP_TOKEN="<temporary-token-from-hub>"
```

Do not commit real tokens.

Initialize:

```bash
INIT_RESPONSE_HEADERS=/tmp/mcp-init-headers.txt
INIT_RESPONSE_BODY=/tmp/mcp-init-body.txt

curl -fsS -D "$INIT_RESPONSE_HEADERS" -o "$INIT_RESPONSE_BODY" \
  -X POST \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -H "Authorization: Bearer $TEMP_TOKEN" \
  -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"smoke","version":"0.1"}}}' \
  "$MCP_ENDPOINT_URL"

SESSION_ID="$(awk 'tolower($1)=="mcp-session-id:" {print $2}' "$INIT_RESPONSE_HEADERS" | tr -d '\r\n')"
```

Send initialized notification:

```bash
curl -fsS \
  -X POST \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -H "Authorization: Bearer $TEMP_TOKEN" \
  -H "Mcp-Session-Id: $SESSION_ID" \
  -d '{"jsonrpc":"2.0","method":"notifications/initialized","params":{}}' \
  "$MCP_ENDPOINT_URL" >/dev/null
```

List tools:

```bash
curl -fsS \
  -X POST \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -H "Authorization: Bearer $TEMP_TOKEN" \
  -H "Mcp-Session-Id: $SESSION_ID" \
  -d '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
  "$MCP_ENDPOINT_URL" > /tmp/mcp-tools.sse

python3 - << 'PY'
import json
import re
from collections import Counter

raw = open("/tmp/mcp-tools.sse", encoding="utf-8").read()
match = re.search(r"^data:\s*(.+)$", raw, re.MULTILINE)
payload = json.loads(match.group(1) if match else raw)
tools = payload.get("result", {}).get("tools", [])
print(f"total_tools={len(tools)}")
for prefix, count in Counter(t["name"].split("__")[0] for t in tools).most_common():
    print(f"{prefix}={count}")
PY
```

Smoke call one read-only tool:

```bash
curl -fsS \
  -X POST \
  -H "Content-Type: application/json" \
  -H "Accept: application/json, text/event-stream" \
  -H "Authorization: Bearer $TEMP_TOKEN" \
  -H "Mcp-Session-Id: $SESSION_ID" \
  -d '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"<mcp-name>__<read-only-tool>","arguments":{}}}' \
  "$MCP_ENDPOINT_URL" > /tmp/mcp-smoke.sse
```

Review output privately and redact anything sensitive before sharing.

Revoke temporary token through your hub UI or private admin script.

## Claude Chat Connection

Current remote MCP connector steps can change. Use the latest Claude documentation for exact UI names.

Generic flow:

1. Open Claude settings.
2. Go to connectors or custom integrations.
3. Add a custom remote MCP connector.
4. Enter the HTTPS MCP endpoint URL.
5. Configure OAuth client credentials only if your server requires pre-registered OAuth clients.
6. Authorize the connector.
7. Enable the connector in a conversation.
8. Test one read-only tool.

Permission policy:

- read-only tools can be allowed after review
- write tools should require approval
- destructive or payment tools should be disabled unless there is a strong policy

## ChatGPT Connection

Remote MCP support may be available through ChatGPT connectors, developer mode, deep research, or API tools depending on plan and current availability.

Generic flow:

1. Enable the required ChatGPT feature for custom MCP or developer mode.
2. Add or create an app/connector for your remote MCP server.
3. Enter the HTTPS MCP endpoint URL.
4. Complete OAuth or bearer auth setup as required.
5. Add the connector as a source/tool in chat or a prompt.
6. Test one read-only query.

For API-based use, configure the request with an MCP tool pointing at the remote server URL and an allowlist of safe tools.

## Acceptance

- initialize succeeds
- tools/list returns expected tools
- read-only smoke call succeeds
- temporary token is revoked
- client connector appears in Claude Chat or ChatGPT where available
- one real chat invocation succeeds
- write tools require approval
- no sensitive output was posted publicly
