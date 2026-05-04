# Contributing

Contributions are welcome if they keep the repository public-safe.

## Rules

- Do not add real domains, hostnames, emails, tokens, keys, UUIDs, or customer data.
- Use placeholders such as `<hub-domain>`, `<ssh-alias>`, and `<namespace-id>`.
- Keep examples reproducible without requiring private infrastructure.
- Run the audit before opening a pull request.

```bash
bash scripts/audit-public.sh
```

## Good Contributions

- additional hub adapter notes
- safer deployment templates
- clearer rollback steps
- better secret handling patterns
- client compatibility notes with official documentation links

## Not Accepted

- copied private runbooks
- screenshots with account details
- hardcoded credentials
- unpinned production deployment examples
- destructive workflows without approval gates
