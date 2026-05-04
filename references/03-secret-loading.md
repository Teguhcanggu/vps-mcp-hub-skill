# Phase 3 - Secret Loading

Goal: move secret values into the VPS or secret manager without exposing them in chat, logs, git, or shell history.

## Approved Patterns

- interactive SSH paste into a restrictive file
- password manager CLI from an authenticated shell
- CI/CD secret store
- existing encrypted deployment flow

Do not paste secret values into an AI chat.

## Pattern A - Interactive SSH Paste

```bash
ssh <ssh-alias>
umask 077
mkdir -p /opt/mcp-hub/secret-store/values
cat > /opt/mcp-hub/secret-store/values/<mcp-name>_<scope>_<credential-type>
# paste value, press Enter, then Ctrl-D
chmod 600 /opt/mcp-hub/secret-store/values/<mcp-name>_<scope>_<credential-type>
wc -c /opt/mcp-hub/secret-store/values/<mcp-name>_<scope>_<credential-type>
exit
```

Only report byte count and permission, not content.

## Pattern B - Password Manager CLI

Example shape:

```bash
ssh <ssh-alias>
umask 077
mkdir -p /opt/mcp-hub/secret-store/values
password-manager-cli read "<vault-reference>" \
  > /opt/mcp-hub/secret-store/values/<mcp-name>_<scope>_<credential-type>
chmod 600 /opt/mcp-hub/secret-store/values/<mcp-name>_<scope>_<credential-type>
exit
```

Replace `password-manager-cli` with the tool approved by the owner.

## Pattern C - Env File For Compose

When Docker Compose needs an `env_file`, generate it on the VPS:

```bash
ssh <ssh-alias>
umask 077
cd /opt/mcp-hub
cat > <mcp-name>.env
# paste KEY=value lines, press Enter, then Ctrl-D
chmod 600 <mcp-name>.env
exit
```

Never commit this file.

## Secret Reference Metadata

Store metadata without values:

```yaml
- ref: <mcp-name>/<scope>/<credential-type>
  env_var_name: <ENV_VAR_NAME>
  source: <password-manager-reference>
  used_by_mcp: <mcp-name>
  pinned_version: <version-or-sha>
  rotated_at: <YYYY-MM-DD>
```

This file may still reveal sensitive architecture. Keep it private unless it is fully generic.

## Safe Verification

```bash
ssh <ssh-alias> "
F=/opt/mcp-hub/secret-store/values/<filename>
stat -c 'mode=%a owner=%U size=%s' \"\$F\"
"
```

Do not show prefixes, suffixes, hashes, or full file content in public logs unless your security team has explicitly approved that practice.

## Rotation

1. Create a new credential at the provider.
2. Replace the VPS secret file or secret manager entry.
3. Restart the sidecar or update the hub registration if needed.
4. Run a read-only smoke test.
5. Revoke the old credential.
6. Record the rotation date without recording the value.
