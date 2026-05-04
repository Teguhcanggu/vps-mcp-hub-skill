#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v rg >/dev/null 2>&1; then
  echo "ripgrep is required for audit-public.sh" >&2
  exit 2
fi

echo "Running public safety audit in $ROOT"

PRIVATE_MARKERS=(
  'https://[^[:space:]]*(prod|staging|internal|admin)[^[:space:]]*'
  'ssh[[:space:]]+[A-Za-z0-9._-]+@[A-Za-z0-9._-]+'
  '/Users/[A-Za-z0-9._-]+/'
  '/home/[A-Za-z0-9._-]+/'
  '/var/secrets?/'
  'secret-store/values/[A-Za-z0-9_-]+'
  '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}'
  'srv[0-9]+[.-][A-Za-z0-9.-]+'
)

SECRET_PATTERNS=(
  'sk-[A-Za-z0-9_-]{16,}'
  'sk-ant-[A-Za-z0-9_-]{16,}'
  'ghp_[A-Za-z0-9_]{20,}'
  'github_pat_[A-Za-z0-9_]{20,}'
  'xox[baprs]-[A-Za-z0-9-]{10,}'
  'AKIA[0-9A-Z]{16}'
  '-----BEGIN (RSA |OPENSSH |EC |DSA )?PRIVATE KEY-----'
  '[A-Za-z0-9_.-]+@[A-Za-z0-9_.-]+\.[A-Za-z]{2,}'
  'password[[:space:]]*[:=][[:space:]]*[^<[:space:]][^[:space:]]+'
  'client_secret[[:space:]]*[:=][[:space:]]*[^<[:space:]][^[:space:]]+'
  'api_key[[:space:]]*[:=][[:space:]]*[^<[:space:]][^[:space:]]+'
)

FAIL=0

echo "Checking private markers..."
for pattern in "${PRIVATE_MARKERS[@]}"; do
  if rg -n --hidden --glob '!.git' --glob '!scripts/audit-public.sh' -e "$pattern" .; then
    echo "Private marker audit failed for pattern: $pattern" >&2
    FAIL=1
  fi
done

if [ -f .audit-extra-patterns ]; then
  echo "Checking local extra patterns from .audit-extra-patterns..."
  while IFS= read -r pattern; do
    [ -z "$pattern" ] && continue
    case "$pattern" in \#*) continue ;; esac
    if rg -n --hidden --glob '!.git' --glob '!scripts/audit-public.sh' -e "$pattern" .; then
      echo "Local extra pattern audit failed for pattern: $pattern" >&2
      FAIL=1
    fi
  done < .audit-extra-patterns
fi

echo "Checking secret-like patterns..."
for pattern in "${SECRET_PATTERNS[@]}"; do
  if rg -n --hidden --glob '!.git' --glob '!scripts/audit-public.sh' -e "$pattern" .; then
    echo "Secret pattern audit failed for pattern: $pattern" >&2
    FAIL=1
  fi
done

echo "Checking forbidden files..."
if find . -type f \( \
  -name '.env' -o \
  -name '.env.*' -o \
  -name '*.pem' -o \
  -name '*.key' -o \
  -name 'cookies*.txt' -o \
  -name '*.cookie' \
\) ! -name '.env.example' | grep .; then
  echo "Forbidden file audit failed." >&2
  FAIL=1
fi

if [ "$FAIL" -ne 0 ]; then
  echo "Audit failed. Remove private data before publishing." >&2
  exit 1
fi

echo "Audit passed. No known private markers or secret patterns found."
