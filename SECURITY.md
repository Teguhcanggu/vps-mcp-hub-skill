# Security Policy

This repository is designed to be public. Do not add private infrastructure details or secret values.

## Never Commit

- `.env` files
- API keys
- OAuth client secrets
- session cookies
- private SSH keys
- real production domains that should not be public
- internal hostnames
- user emails
- customer data
- generated smoke-test outputs containing private data
- secret-store values

## Secret Handling

Use one of these patterns:

- password manager references
- CI/CD secret store
- interactive SSH paste into restrictive files
- encrypted deployment flow approved by the infrastructure owner

Documentation may include env var names such as `<PROVIDER_TOKEN_ENV_NAME>`, but must never include values.

## Publishing Checklist

Before publishing:

```bash
bash scripts/audit-public.sh
git status --short
```

Also review manually:

- all links
- all shell snippets
- all comments in templates
- commit history
- issue templates or screenshots, if added later

## Remote MCP Risk

Remote MCP servers can receive sensitive context from AI clients. They may also perform actions through connected services. Use least privilege, clear tool names, read-only defaults, explicit approval for write actions, logging redaction, and regular key rotation.

## Reporting

If you find a private detail accidentally committed to this repo, remove it immediately, rotate any affected credential, and rewrite public history if the repo has already been published.
