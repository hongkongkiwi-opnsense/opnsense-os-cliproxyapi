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
  service state/log dirs are `0700`. The management secret key is only used server-side by
  `ManagementClient` (never returned to the browser). The GUI never lists OAuth tokens in the
  credentials table — only metadata/status/counters.
- **Admin-only sensitive views**: The v8 Management API console intentionally exposes
  admin-only operations behind OPNsense ACL `page-services-cliproxyapi`: raw config/YAML and
  config-path editing, credential JSON upload/download, model provider keys, plugin installs,
  and the management API call. Credential download and raw config views return secrets to the
  authenticated OPNsense admin (explicit button actions); restrict OPNsense admin privileges
  accordingly. `requests/api-call` is not exposed in the GUI.
- **Request filter safety**: Management console JSON/YAML bodies are read with raw request
  values (not OPNsense's `'string'` sanitize filter, which HTML-escapes quotes) and are
  validated/decoded server-side before being forwarded to the proxy.
- **No secret exposure in logs**: helper scripts do not echo client/management/upstream
  API keys; the OAuth login helper writes provider login output only (URLs/device codes).
- **Auth file deletion validation**: both the legacy PHP helper (`^[A-Za-z0-9._-]+\.json$`)
  and the v8 console credential name validation reject path separators/control characters/`..`
  and rely on upstream auth-dir resolution for delete/download.
- **Template escaping**: rendered YAML strings pass through Jinja `tojson` quoting; Extra
  YAML is explicitly admin-controlled raw configuration, and Custom mode runs an
  administrator-maintained file verbatim.
- **Bundled binaries**: upstream Go FreeBSD amd64 release assets are downloaded and verified
  against upstream `checksums.txt` during build (`scripts/fetch-binaries.sh`). `cliproxy-rs`
  is compiled from pinned upstream release source in the FreeBSD CI VM
  (`scripts/build-cliproxy-rs.sh`); license/NOTICE files are packaged under
  `/usr/local/share/doc/cliproxyapi/`.
- **Built-in dashboard**: `/management.html` on the proxy port is separate from OPNsense auth;
  enabling remote access (`management.allow-remote`) or exposing the port exposes that panel
  with only the management key. Keep the listen host on loopback or restrict firewall access.
- **Privilege model**: the service runs as root under `daemon(8)` with syslog output and
  needs access to the config, auth directory and certificate paths. Keep the listen port
  behind firewall rules restricted to trusted LAN/VLANs.
