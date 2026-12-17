# Security Policy

Security is a core design goal of `os-cliproxyapi`. Please report vulnerabilities responsibly.

## Supported Versions

| Version | Supported |
| --- | --- |
| `1.x` | Yes |

## Reporting a Vulnerability

Please **do not** open a public GitHub issue for suspected security vulnerabilities.

Instead, report privately using one of these channels:

1. **GitHub Security Advisories** (preferred): Open the repository's **Security** tab and click **Report a vulnerability**.
2. **Email**: Contact `andy@starship.nexus` with the subject `[SECURITY] os-cliproxyapi: <short summary>`.

Include the OPNsense / FreeBSD release, plugin version/commit, bundled variant/upstream
version, reproduction steps, and potential impact. Expect an initial acknowledgement within
**72 hours**.

## Security Architecture

- **Safe defaults**: Plugin enablement, management API remote access, TLS and
  logging-to-file are off by default; bind host defaults to `127.0.0.1`.
- **Secret handling**: Managed `config.yaml` is written `0600`; OAuth auth directory and
  service state/log dirs are `0700`. The GUI never returns OAuth tokens — auth file listing
  includes metadata only (filename, type, account, size, mtime, disabled).
- **No secret exposure in logs**: helper scripts do not echo client/management/upstream
  API keys; the OAuth login helper writes provider login output only (URLs/device codes).
- **Auth file deletion validation**: filenames must match `^[A-Za-z0-9._-]+\.json$` and
  resolve inside the configured auth directory.
- **Template escaping**: rendered YAML strings pass through Jinja `tojson` quoting; Extra
  YAML is explicitly admin-controlled raw configuration, and Custom mode runs an
  administrator-maintained file verbatim.
- **Bundled binaries**: upstream FreeBSD amd64 release assets are downloaded and verified
  against upstream `checksums.txt` during build (`scripts/fetch-binaries.sh`). Upstream
  license notices are packaged under `/usr/local/share/doc/cliproxyapi/`.
- **Privilege model**: the service runs as root under `daemon(8)` with syslog output and
  needs access to the config, auth directory and certificate paths. Keep the listen port
  behind firewall rules restricted to trusted LAN/VLANs.
