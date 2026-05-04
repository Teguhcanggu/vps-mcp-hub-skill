# Phase 2 - Source Code Prep

Goal: make a custom MCP server deployable as a remote HTTP service.

Skip this phase when the hub can safely run a pinned public package as STDIO.

## Required Files For Custom MCPs

- `serve_http.py` or equivalent HTTP entrypoint
- `Dockerfile`
- `.dockerignore`
- `.github/workflows/build-image.yml` or equivalent CI build

## FastMCP Streamable HTTP Entry

The public template lives at `assets/serve_http.py.template`.

Core pattern:

```python
from main import mcp

def main() -> None:
    mcp.run(
        transport="streamable-http",
        host="0.0.0.0",
        port=8080,
        path="/mcp",
    )
```

Adjust the import to match your codebase.

## Dockerfile Requirements

Use `assets/Dockerfile.template` as a starting point.

Production requirements:

- non-root runtime user
- pinned base image where practical
- no `.env` copied into the image
- no tests or local caches copied into runtime unless needed
- health check for the internal HTTP port
- default port configurable through env vars

## .dockerignore

Recommended baseline:

```text
**/.git
**/.venv
**/__pycache__
**/.pytest_cache
**/.env
**/.env.*
!**/.env.example
**/tests
**/*.log
**/.DS_Store
```

## Image Build

Use GitHub Actions, another CI platform, or a local build. Public example:

```bash
docker build -t ghcr.io/<owner>/<mcp-name>-mcp:sha-<short> .
```

Push only after confirming the image contains no secrets:

```bash
docker run --rm ghcr.io/<owner>/<mcp-name>-mcp:sha-<short> env | grep -Ei 'token|secret|password|key' && exit 1 || true
```

The command above should find nothing sensitive baked into the image. Runtime env vars are added later by compose or the secret manager.

## CI Build

Use `assets/github-actions-build.template.yml`.

The template:

- builds on push to `main`, tag, or manual dispatch
- pushes to GHCR
- emits `sha-<short>` tags
- supports semver tags
- uses the GitHub token for package publishing

## Output

At the end of this phase, produce:

```text
HTTP entrypoint: ready/not-ready
Dockerfile: ready/not-ready
Image: ghcr.io/<owner>/<image>:sha-<short>
Local smoke test: passed/failed
CI build: passed/failed/not-used
```

Do not proceed to production with `latest`.
