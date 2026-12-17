<div align="center">

# OPNsense CLIProxyAPI (`os-cliproxyapi`)

**Native OPNsense plugin that runs [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) or [CLIProxyAPIPlus](https://github.com/kaitranntt/CLIProxyAPIPlus) as a managed AI API gateway on your firewall. Ships both FreeBSD amd64 binaries, renders the v8 `config.yaml` from the GUI, manages client API keys and OAuth auth files, exposes OAuth login helpers, and integrates with configd, rc.d and syslog.**

<p>
  <a href="https://github.com/hongkongkiwi-opnsense/opnsense-os-cliproxyapi/actions/workflows/release.yml"><img src="https://github.com/hongkongkiwi-opnsense/opnsense-os-cliproxyapi/actions/workflows/release.yml/badge.svg" alt="CI Status" /></a>
  <a href="https://github.com/hongkongkiwi-opnsense/opnsense-os-cliproxyapi/releases/latest"><img src="https://img.shields.io/github/v/release/hongkongkiwi-opnsense/opnsense-os-cliproxyapi?label=release" alt="Latest Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-BSD--2--Clause-blue.svg" alt="License: BSD-2-Clause" /></a>
  <img src="https://img.shields.io/badge/OPNsense-25.1%2B-D94F00.svg" alt="OPNsense 25.1+" />
  <img src="https://img.shields.io/badge/FreeBSD-14%20amd64-AB2B28.svg" alt="FreeBSD 14 amd64" />
  <img src="https://img.shields.io/badge/golang-CLIProxyAPI-00ADD8.svg?logo=go" alt="Go binaries" />
</p>

<p>
  <a href="#features">Features</a> ·
  <a href="#variants">Variants</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#usage">Usage</a> ·
  <a href="#configuration">Configuration</a> ·
  <a href="#development--tests">Development</a> ·
  <a href="#uninstall">Uninstall</a>
</p>

</div>

> Unofficial community project. Not affiliated with router-for-me, kaitranntt, or the OPNsense project.

---

## Features

- **Both variants in one package**: bundles `cli-proxy-api` (upstream router-for-me/CLIProxyAPI) and `cli-proxy-api-plus` (kaitranntt/CLIProxyAPIPlus fork). Pick the active variant under **Services → CLIProxyAPI → Settings**; configd/rc.d selects the matching binary and restarts cleanly.
- **GUI-managed v8 configuration**: Settings page renders a complete `config-version: 8` `/usr/local/etc/cliproxyapi/config.yaml` from OPNsense config — listener, TLS, response compression, management API, client API keys, routing/retry/cooldown, proxy URL, OAuth auth directory, logging and pprof.
- **Client API key management**: dedicated **API Keys** page with a grid, enable/disable toggles, random `cpa_…` key generation, and rendering into `access.api-keys`.
- **OAuth login helper + auth file management**: launch provider OAuth flows from the GUI (Claude, Codex, Antigravity, Kimi, xAI, Copilot, Devin, Meta, Google Ultra; plus Qoder, Cursor, Kiro, GitLab, iFlow, Kilo, CodeBuddy and more on the Plus variant). Login output is captured to an admin-readable log; saved credential JSON files are listed (metadata only) and can be deleted from the **Providers & Auth** page.
- **Advanced configuration escape hatches**: append extra top-level YAML roots (`api-keys`, `plugins`, `multimedia`, `client`, `upstream`, `models`) from the GUI, or switch **Config Mode** to *Custom* and manage a standalone `config.custom.yaml` file verbatim.
- **Native OPNsense integration**: standard MVC controllers/models/ACL/Menu, `configd` actions, `rc.d` + boot syshook, `plugins.inc.d` service registration, syslog facility `cliproxyapi`, and an OPNsense dashboard widget.
- **Safe defaults**: service disabled by default, binds to `127.0.0.1`, auth/state directories are mode `0700`, config is mode `0600`, and management API remote access is off until enabled.
- **Signed package / catalog ready**: `scripts/fetch-binaries.sh` downloads and SHA-256-verifies both upstream FreeBSD amd64 releases; `scripts/build-pkg.sh` stages `os-cliproxyapi` with both binaries; the release workflow publishes `dist/*.pkg` on `v*` tags and notifies `hongkongkiwi-opnsense/opnsense-packages`.

## Variants

| Variant | Upstream | Included binary | Notes |
| --- | --- | --- | --- |
| `main` (default) | [`router-for-me/CLIProxyAPI`](https://github.com/router-for-me/CLIProxyAPI) | `/usr/local/bin/cliproxyapi` | Core gateway: OpenAI/Gemini/Claude/Codex/Grok/Kimi/Meta/Devin providers, Management API, SDK. |
| `plus` | [`kaitranntt/CLIProxyAPIPlus`](https://github.com/kaitranntt/CLIProxyAPIPlus) | `/usr/local/bin/cliproxyapi-plus` | Tracks upstream daily plus extra third-party providers and OAuth flows (Qoder, Cursor, Kiro, GitLab Duo, iFlow, Kilo, CodeBuddy, GitHub Copilot device flow, etc.). |

Both binaries are FreeBSD 14 `amd64` builds from the upstream releases. The plugin version and bundled upstream versions are shown in the GUI (Overview/Diagnostics) and stored in `/usr/local/share/cliproxyapi/upstream-versions.json`.

## Architecture

```mermaid
flowchart LR
  Client["LAN clients\nOpenAI / Claude / Gemini SDKs"] -->|"HTTP :8317"| CPA["CLIProxyAPI or CLIProxyAPIPlus\n(rc.d + daemon + syslog)"]
  GUI["OPNsense GUI\nServices → CLIProxyAPI"] -->|"configd / templates"| CFG["/usr/local/etc/cliproxyapi/config.yaml"]
  CFG --> CPA
  CPA -->|"OAuth JSON credentials"| AUTH["/var/db/cliproxyapi/auths"]
  CPA --> Up["Upstream providers\nClaude / Codex / Gemini / Grok / Kimi / Meta …"]
```

- **Service control**: `/usr/local/etc/rc.d/cliproxyapi` runs `/usr/sbin/daemon -f -S -T cliproxyapi` around `scripts/OPNsense/CliProxyApi/run_service.sh`, which selects the binary from `/etc/rc.conf.d/cliproxyapi` and `cd`s into `/var/db/cliproxyapi`.
- **OpenAPI-compatible endpoints**: clients talk to the listen port using the OpenAI, Anthropic (Claude), Gemini or Codex protocol paths exposed by CLIProxyAPI.
- **Configuration files**: `/usr/local/etc/cliproxyapi/config.yaml` (managed) or `/usr/local/etc/cliproxyapi/config.custom.yaml` (custom mode). OAuth credentials live in `/var/db/cliproxyapi/auths`.
- **Logging**: stdout/stderr is sent to syslog with tag `cliproxyapi`; the Diagnostics page reads it from `/var/log/system/latest.log`. Enabling **Log to Rotating Files** additionally writes under `/var/db/cliproxyapi/logs`.

## Installation

> Package ABI is `FreeBSD:14:amd64` (OPNsense 25.1+). `os-cliproxyapi` is published through [`hongkongkiwi-opnsense/opnsense-packages`](https://github.com/hongkongkiwi-opnsense/opnsense-packages) once a `v*` release is tagged.

### Option A — OPNsense package repository (recommended)

Run as `root` on the firewall:

```sh
fetch -o /tmp/bootstrap.sh https://github.com/hongkongkiwi-opnsense/opnsense-packages/releases/latest/download/bootstrap.sh && sh /tmp/bootstrap.sh
pkg install -y os-cliproxyapi
```

Then open **Services → CLIProxyAPI** in the web UI.

### Option B — Deploy over SSH from macOS/Linux (development)

Downloads and checksum-verifies both upstream binaries if missing, then syncs the plugin + binaries to your firewall:

```sh
./scripts/deploy.sh root@192.168.1.1
```

### Option C — Build a FreeBSD `.pkg`

```sh
sh scripts/fetch-binaries.sh     # downloads + verifies both upstream FreeBSD amd64 binaries into dist/
sh scripts/build-pkg.sh           # on FreeBSD/OPNsense: emits dist/os-cliproxyapi-1.0.0.pkg (stages otherwise)
```

On FreeBSD install the local package with `pkg add dist/os-cliproxyapi-1.0.0.pkg`.

### Post-install

1. Open **Services → CLIProxyAPI → Settings**, set **Bind Host** (e.g. a LAN firewall IP or `0.0.0.0`), **Listen Port** (default `8317`), enable the service, and click **Save & Apply**.
2. Allow the listen port in **Firewall → Rules → LAN** (or restrict to trusted VLANs).
3. Add one or more client keys under **API Keys**.
4. Configure upstream providers under **Settings → Extra YAML** (e.g. `api-keys:` provider groups) or use **Custom** config mode, then sign in accounts under **Providers & Auth**.
5. Test with **Test Endpoint** on the Overview page.

## Usage

### Client endpoints

By default the gateway listens on `http://<firewall>:8317`:

```sh
# OpenAI-compatible
curl http://192.168.1.1:8317/v1/models -H "Authorization: Bearer cpa_…"

# Anthropic/Claude-compatible clients use /v1/messages
# Gemini-compatible clients use the /v1beta endpoints
# Example: point Claude Code / Codex / OpenAI SDKs at the gateway base URL
```

Client authentication uses the keys rendered from **API Keys** (`access.api-keys`). OAuth sessions obtained through the login helper are stored as JSON files in `/var/db/cliproxyapi/auths`.

### OAuth login helper

Open **Services → CLIProxyAPI → Providers & Auth**, choose a provider, and click **Start OAuth Login**. The flow runs in the background and writes the login URL/device code to the **OAuth Login Log** box.

- **Device-code flows** (e.g. Codex device, Copilot) can be completed directly in a browser on any machine.
- **Browser callback flows** redirect to `127.0.0.1:<callback-port>` on the firewall. Forward that port over SSH before opening the URL, e.g. `ssh -L 54545:127.0.0.1:54545 root@192.168.1.1`.
- Plus-only providers appear in the dropdown when the **CLIProxyAPIPlus** variant is selected.
- Saved auth files are listed on the same page (filename, type, account, size, modified, status) and can be deleted individually. Tokens are never displayed.

### Management API

Set **Management Secret Key** in Settings to enable `/v8/management` (and legacy `/v0/management`). Keep **Management API: Allow Remote** off unless you need remote management; OPNsense itself is the primary control plane.

```sh
curl http://127.0.0.1:8317/v8/management/... -H "Authorization: Bearer <secret-key>"
```

### Service control / diagnostics

```sh
configctl cliproxyapi status
configctl cliproxyapi restart
configctl cliproxyapi reconfigure    # reload templates from OPNsense config
configctl cliproxyapi stats
configctl cliproxyapi logs service 200
```

Or use **Services → CLIProxyAPI → Overview / Diagnostics & Logs** for Start/Stop/Restart, endpoint health check (`/v1/models`), syslog/oauth/rotating-file log viewers, and version info.

## Configuration

Full reference and ready-to-paste examples live in [`docs/CONFIGURATION.md`](docs/CONFIGURATION.md). Highlights:

- **Managed mode** (default): the **Settings** form plus **Extra YAML** produce `/usr/local/etc/cliproxyapi/config.yaml` on `Save & Apply` / `configctl template reload OPNsense/CliProxyApi`. GUI-emitted top-level sections are `server`, `management`, `access`, `routing`, `requests`, `oauth`, `observability`. Extra YAML is appended verbatim for other top-level roots such as `api-keys`, `plugins`, `multimedia`, `client`, `upstream`, `models`.
- **Custom mode**: select *Custom* and point **Custom Config Path** at `/usr/local/etc/cliproxyapi/config.custom.yaml` (or your own path). The plugin runs that file verbatim and does not render over it — use it when you need to override `oauth.providers`, nested `server` options, etc.
- **Secrets**: `config.yaml` is chmod `0600`; the auth directory is `0700`. Do not commit real keys.
- **Key files**: `/usr/local/etc/cliproxyapi/config.yaml`, `/etc/rc.conf.d/cliproxyapi`, `/usr/local/share/cliproxyapi/upstream-versions.json`, `/var/db/cliproxyapi/auths/*.json`, `/var/log/cliproxyapi/oauth-login.log`.

Example **Extra YAML** (top-level provider groups):

```yaml
api-keys:
  openai-compatibility:
    - name: openrouter
      base-url: https://openrouter.ai/api/v1
      keys:
        - api-key: sk-or-v1-...
      models:
        - name: moonshotai/kimi-k2
          alias: kimi-k2
```

## Development & Tests

```sh
# PHP syntax + unit tests / XML validation
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php

# Shell syntax
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/* \
         src/opnsense/scripts/OPNsense/CliProxyApi/*.sh; do
  [ -f "$f" ] && sh -n "$f"
done

# Fetch upstream binaries + build package
sh scripts/fetch-binaries.sh
sh scripts/build-pkg.sh
```

Layout:

| Path | Description |
| --- | --- |
| `src/etc/` | `rc.d`, boot syshook, `plugins.inc.d` service/syslog hooks. |
| `src/opnsense/mvc/` | Models (`OPNsense\CliProxyApi`), controllers/API, forms, Volt UI, OAuth provider registry. |
| `src/opnsense/scripts/OPNsense/CliProxyApi/` | Config apply, service runner, stats, logs, OAuth login, auth-file helpers. |
| `src/opnsense/service/` | `actions.d` configd actions, Jinja templates (`config.yaml`, `rc.conf.d`), Syslog filter. |
| `src/opnsense/www/js/widgets/` | Dashboard widget (`CliProxyApi`). |
| `scripts/` | Upstream binary fetch/verify, `.pkg` staging/build, SSH deploy, uninstall. |
| `tests/` | PHP unit/XML/tooling checks. |

## Uninstall

For package installs:

```sh
pkg delete os-cliproxyapi
```

For source/SSH installs:

```sh
sh scripts/uninstall.sh           # removes plugin files and binaries, keeps state/config
sh scripts/uninstall.sh --purge   # also removes /usr/local/etc/cliproxyapi, /var/db/cliproxyapi, /var/log/cliproxyapi
```

## Related OPNsense Plugins

Part of the [`hongkongkiwi-opnsense`](https://github.com/hongkongkiwi-opnsense) OPNsense plugin collection:

- **[`opnsense-packages`](https://github.com/hongkongkiwi-opnsense/opnsense-packages)** — Unified signed FreeBSD/OPNsense `pkg` repository hosting all `os-*` plugins.
- **[`os-proxycheap`](https://github.com/hongkongkiwi-opnsense/opnsense-os-proxycheap)** — Proxy-Cheap account sync and PF/Xray policy routing.
- **[`os-stealth-tunnels`](https://github.com/hongkongkiwi-opnsense/opnsense-os-stealth-tunnels)** — VLESS+Reality, Hysteria2, AmneziaWG, residual exit-node failover.

## License

BSD-2-Clause for this plugin — see [LICENSE](LICENSE). Bundled CLIProxyAPI and CLIProxyAPIPlus binaries are MIT-licensed; their license files are installed under `/usr/local/share/doc/cliproxyapi/`. See [CHANGELOG.md](CHANGELOG.md), [CONTRIBUTING.md](CONTRIBUTING.md), and [SECURITY.md](SECURITY.md).
