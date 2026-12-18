<div align="center">

# OPNsense CLIProxyAPI (`os-cliproxyapi`)

**Native OPNsense plugin that runs [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI), [CLIProxyAPIPlus](https://github.com/kaitranntt/CLIProxyAPIPlus), or [cliproxy-rs](https://github.com/vayungodara/cliproxy-rs) as a managed AI API gateway on your firewall. One package bundles all three FreeBSD amd64 binaries; the GUI generates the v8 `config.yaml`, exposes an OPNsense-native Management API console (providers, OAuth/credentials, client keys, model aliases, raw YAML/path config, plugins, logs/usage), and gates capabilities per variant.**

<p>
  <a href="https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi/actions/workflows/release.yml"><img src="https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi/actions/workflows/release.yml/badge.svg" alt="CI Status" /></a>
  <a href="https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi/releases/latest"><img src="https://img.shields.io/github/v/release/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi?label=release" alt="Latest Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-BSD--2--Clause-blue.svg" alt="License: BSD-2-Clause" /></a>
  <img src="https://img.shields.io/badge/OPNsense-25.1%2B-D94F00.svg" alt="OPNsense 25.1+" />
  <img src="https://img.shields.io/badge/FreeBSD-14%20amd64-AB2B28.svg" alt="FreeBSD 14 amd64" />
  <img src="https://img.shields.io/badge/golang-CLIProxyAPI-00ADD8.svg?logo=go" alt="Go binaries" />
  <img src="https://img.shields.io/badge/rust-cliproxy--rs-000000.svg?logo=rust" alt="Rust variant" />
</p>

<p>
  <a href="#features">Features</a> ·
  <a href="#variants">Variants</a> ·
  <a href="#management-console">Management Console</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#installation">Installation</a> ·
  <a href="#configuration">Configuration</a> ·
  <a href="#development--tests">Development</a> ·
  <a href="#uninstall">Uninstall</a>
</p>

</div>

> Unofficial community project. Not affiliated with router-for-me, kaitranntt, vayungodara, or the OPNsense project.

---

## Features

- **Three variants, one plugin package**: bundles `/usr/local/bin/cliproxyapi` (router-for-me/CLIProxyAPI), `/usr/local/bin/cliproxyapi-plus` (kaitranntt/CLIProxyAPIPlus) and `/usr/local/bin/cliproxy-rs` (vayungodara Rust rewrite). Pick the active variant under **Services → CLIProxyAPI → Settings**; configd/rc.d selects the matching binary and restarts cleanly.
- **OPNsense-native management console**: the GUI talks to the proxy's own v8 Management API on localhost using the configured management secret key — no browser access to the proxy port is required, and OPNsense login, ACLs and CSRF protect everything.
- **Providers & models**: structured `api-keys` provider-group editor with templates for OpenAI-compatible, Claude, Codex, Gemini, Gemini Interactions, Vertex, xAI and Meta; OAuth model alias editor; live `/v1/models` catalog and per-channel model-definition viewer.
- **OAuth & credentials lifecycle**: start provider OAuth logins through the v8 Management API, poll/cancel, copy login URL/device code, paste headless callback URLs, bind Sign in with ChatGPT (SIWC); list rich credential status, enable/disable, refresh one/all, verify inference, reset cooldown, upload/download JSON, edit metadata fields, import Vertex service accounts, delete files. Plus a CLI login-helper fallback for Plus-only providers and `codex-device`.
- **GUI-managed v8 configuration**: Settings renders a complete `config-version: 8` `/usr/local/etc/cliproxyapi/config.yaml` — listener, TLS, response compression, management API, routing/retry/cooldown, requests/proxy, OAuth auth dir, logging, usage and pprof (pprof omitted on `cliproxy-rs`). Client API keys live on their own grid and render into `access.api-keys`.
- **Advanced config surface**: browse/edit raw `config.yaml` through `GET/PUT /config.yaml`; generic v8 config-path console (GET/PUT/PATCH/DELETE any node, e.g. `routing/strategy`, `api-keys/codex`, `plugins/configs/...`); plugin list, plugin store list/install
 and plugin delete.
- **Diagnostics**: endpoint health test (`/v1/models`), management API connectivity, upstream latest-release check per variant, app logs API, error-log listing, usage-by-API-key counters, syslog (`cliproxyapi`), rotating file logs, and CLI OAuth helper log.
- **Client connection helpers**: copyable OpenAI, Claude/Anthropic and Gemini base URLs plus ready snippets for Claude Code, Codex CLI, OpenAI SDK and OpenCode; built-in `/management.html` dashboard link (embedded in `cliproxy-rs`, downloadable control panel on Go variants).
- **Capability-aware UI**: per-variant capability matrix hides/marks unsupported settings and providers (e.g. `cliproxy-rs` lacks pprof, media relay, Copilot/Google Ultra/Plus-only OAuth and newer Go v8 settings) and shows explicit limitation notes.
- **Native OPNsense integration**: MVC controllers/models/ACL/Menu, `configd` actions, `rc.d` + boot syshook, `plugins.inc.d` service registration, syslog facility, dashboard widget, and safe defaults (disabled, loopback bind, auth dir `0700`, config `0600`).
- **Signed package / catalog ready**: `scripts/fetch-binaries.sh` downloads and SHA-256-verifies both Go FreeBSD releases; `scripts/build-cliproxy-rs.sh` compiles `cliproxy-rs` for FreeBSD amd64; `scripts/build-pkg.sh` stages all three; the workflow publishes `dist/*.pkg` on `v*` tags and notifies `opnsense-packages`.

## Variants

| Variant | Upstream | Included binary | Capability notes |
| --- | --- | --- | --- |
| `main` (default) | [`router-for-me/CLIProxyAPI`](https://github.com/router-for-me/CLIProxyAPI) | `/usr/local/bin/cliproxyapi` | Reference Go implementation (v8.1.x): all providers/OAuth listed in upstream docs, full Management API, pprof, plugins, media relay config. |
| `plus` | [`kaitranntt/CLIProxyAPIPlus`](https://github.com/kaitranntt/CLIProxyAPIPlus) | `/usr/local/bin/cliproxyapi-plus` | Upstream fork + extra providers/OAuth flows: Qoder, Cursor, Kiro, GitLab Duo, iFlow, Kilo, CodeBuddy, GitHub Copilot device flow, etc. Some extra flows are exposed through the CLI login helper. |
| `rs` | [`vayungodara/cliproxy-rs`](https://github.com/vayungodara/cliproxy-rs) | `/usr/local/bin/cliproxy-rs` | Rust rewrite targeting CLIProxyAPI **v8.0.35**; same config/credentials/client routes/v8 API. No upstream FreeBSD binary — compiled in CI. Gaps: no pprof, no release media relay, no Copilot/Google Ultra/Plus-only OAuth, partial plugins/Home, `server/latest-version` not served (UI uses GitHub), newer v8.0.36+ Go settings preserved but ignored. Dashboard embedded at `/management.html`. Default routing adds `soonest-reset`. |

**Why one package?** One `os-cliproxyapi` pkg installs all binaries and a single plugin namespace (`OPNsense\CliProxyApi`), menu, ACL, config root and service. Three separate plugin packages would collide on menu/ACL/config paths; the variant selector gives the same install/switch experience without conflicts. Upstream versions bundled for all variants are shown in the GUI and stored in `/usr/local/share/cliproxyapi/upstream-versions.json`.

## Management Console

Menu: **Services → CLIProxyAPI**

| Page | What it exposes |
| --- | --- |
| Overview | Service state, variant + bundled versions, endpoint, config mode, client/auth counts, Management API state, credentials/provider-group summary, start/stop/restart/apply, endpoint health test, latest upstream release check, client connection snippets, built-in dashboard link. |
| Providers | Provider API-key groups per provider type (`api-keys.*`) with examples and save/delete, OAuth model aliases (`oauth/model-alias`), live model catalog and channel model definitions. |
| OAuth & Credentials | v8 OAuth login (`oauth/auth-url`, poll `oauth/status`, cancel `oauth/session`), headless callback paste (`oauth/callback`), SIWC bind, CLI login-helper fallback; credentials table from `GET /credentials` with status/disable/refresh/verify/cooldown/models/fields/download/delete, JSON upload, Vertex multipart import, refresh-all/delete-all. |
| API Keys | Client access API key grid (`access.api-keys`) with random key generation and enable/disable. |
| Advanced Config | Raw `config.yaml` load/save/download, generic v8 config-path console, plugin list/delete and plugin store list/install. |
| Settings | All managed config fields, management secret key generator, Extra YAML, Custom config mode, capability notes and hidden unsupported fields. |
| Diagnostics & Logs | Stats, endpoint test, latest release, app logs/errors/usage APIs, syslog, OAuth log and rotating file logs. |

**Management key requirement**: the console calls `http://<localhost-or-bind>:<port>/v8/management` with the key from **Settings → Management Secret Key**. `management.allow-remote` stays off by default (localhost only). Use **Generate Management Key** in Settings if you do not have one, then **Save & Apply**. The GUI never sends the management key to the browser; all calls are proxied server-side through OPNsense ACL-protected endpoints.

**Built-in dashboard vs this console**: `cliproxy-rs` embeds a full dashboard at `/management.html`; Go variants serve a downloadable control panel at the same path. The Overview page links to it when enabled. Prefer the OPNsense console for day-to-day management because it stays behind OPNsense auth/ACL and works across all variants. If you want to edit through the built-in dashboard as the source of truth, use **Custom** config mode so OPNsense templates do not overwrite `config.yaml`; in **Managed** mode, Settings/Extra YAML is the source of truth.

## Architecture

```mermaid
flowchart LR
  Browser["OPNsense Web UI\n(admin session + ACL)"] --> MVC["OPNsense MVC plugin\n(CliProxyApi pages/API)"]
  MVC -->|"configd / templates"| CFG["/usr/local/etc/cliproxyapi/config.yaml"]
  MVC -->|"localhost v8 Management API\n(management secret, server-side)"| MGMT["/v8/management"]
  CFG --> CPA["CLIProxyAPI / CLIProxyAPIPlus / cliproxy-rs\n(rc.d + daemon + syslog)"]
  MGMT --> CPA
  CPA -->|"OAuth JSON credentials"| AUTH["/var/db/cliproxyapi/auths"]
  CPA --> Up["Upstream providers\nClaude / Codex / Gemini / Grok / Kimi / Meta …"]
  Clients["LAN clients\nOpenAI / Claude / Gemini SDKs"] -->|"HTTP :8317"| CPA
```

- **Service control**: `/usr/local/etc/rc.d/cliproxyapi` runs `/usr/sbin/daemon -f -S -T cliproxyapi` around `scripts/OPNsense/CliProxyApi/run_service.sh`, selecting `/usr/local/bin/cliproxyapi`, `cliproxyapi-plus` or `cliproxy-rs` from `/etc/rc.conf.d/cliproxyapi` and working from `/var/db/cliproxyapi`.
- **Config files**: `/usr/local/etc/cliproxyapi/config.yaml` (managed) or custom path; OAuth credentials in `/var/db/cliproxyapi/auths` (mode `0700`); upstream versions `/usr/local/share/cliproxyapi/upstream-versions.json`; docs/licenses under `/usr/local/share/doc/cliproxyapi`.
- **Logging**: stdout/stderr goes to syslog tag `cliproxyapi`; optional rotating logs under `/var/db/cliproxyapi/logs`; CLI login helper log `/var/log/cliproxyapi/oauth-login.log`.

## Installation

> Package ABI `FreeBSD:14:amd64` (OPNsense 25.1+). Published via [`hongkongkiwi-selfhosted/opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) once the `v*` release is tagged.

### Option A — OPNsense package repository (recommended)

```sh
fetch -o /tmp/bootstrap.sh https://github.com/hongkongkiwi-selfhosted/opnsense-packages/releases/latest/download/bootstrap.sh && sh /tmp/bootstrap.sh
pkg install -y os-cliproxyapi
```

Then open **Services → CLIProxyAPI** in the web UI.

### Option B — Deploy over SSH from macOS/Linux (development)

Requires all three binaries staged in `dist/` (build `cliproxy-rs` on FreeBSD or extract from the release package); syncs plugin files + binaries:

```sh
./scripts/deploy.sh root@192.168.1.1
```

### Option C — Build a FreeBSD `.pkg`

On FreeBSD/OPNsense or the FreeBSD CI VM:

```sh
sh scripts/fetch-binaries.sh        # Go main + plus, checksum-verified into dist/
sh scripts/build-cliproxy-rs.sh     # Rust cliproxy-rs compiled for FreeBSD amd64
sh scripts/build-pkg.sh             # emits dist/os-cliproxyapi-1.1.2.pkg
```

`build-cliproxy-rs.sh` needs Rust 1.88+ (CI uses FreeBSD `rust` package), `cmake`, `clang`/libclang for bindgen, `perl`, and ~2 GB memory to link.

### Post-install

1. **Services → CLIProxyAPI → Settings**: set **Bind Host** (loopback default; use `0.0.0.0` or LAN firewall IP for LAN clients), **Listen Port** (`8317`), **Variant** (`main` / `plus` / `rs`), generate/set a **Management Secret Key**, enable, and click **Save & Apply**.
2. Allow the listen port in **Firewall → Rules → LAN** if serving LAN clients.
3. Add client keys under **API Keys**; add upstream providers under **Providers** or **Settings → Extra YAML** / Custom config.
4. Sign in provider accounts under **OAuth & Credentials** (or CLI login helper), then **Test Endpoint** on Overview.

## Configuration

Full reference + examples: [`docs/CONFIGURATION.md`](docs/CONFIGURATION.md). Key points:

- **Managed mode**: Settings form + Extra YAML render `/usr/local/etc/cliproxyapi/config.yaml`. Emitted top-level sections: `server`, `management`, `access`, `routing`, `requests`, `oauth`, `observability` (omit `pprof` on `rs`). Extra YAML appends top-level roots such as `api-keys`, `multimedia`, `plugins`, `client`, `upstream`, `models`, `credentials`.
- **Custom mode**: point **Custom Config Path** at a standalone file (default `/usr/local/etc/cliproxyapi/config.custom.yaml`); templates never overwrite it. Best when using the built-in dashboard or complete upstream config.
- **Management API**: v8 console endpoints under `/v8/management`; localhost calls need only the secret key. `management.allow-remote` stays off unless you explicitly expose the management API.
- **Variant differences**: `rs` targets v8.0.35, lacks pprof/media relay/Copilot/Google Ultra/Plus-only providers, has partial plugins/Home, defaults `soonest-reset` routing (template forces `round-robin` unless `rs`), and ignores newer v8 settings while preserving them in YAML. The UI shows capability notes and hides unsupported fields.
- **Secrets**: `config.yaml` mode `0600`, auth dir `0700`; GUI never logs or returns the management key to the browser. Credential JSON download is available only to OPNsense admins and should be handled carefully.

## Development & Tests

```sh
# PHP syntax + unit tests / XML/tooling checks
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php

# Shell syntax
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/* \
         src/opnsense/scripts/OPNsense/CliProxyApi/*.sh; do
  [ -f "$f" ] || continue
  sh -n "$f"
done

# Upstream binaries + package staging
sh scripts/fetch-binaries.sh
sh scripts/build-cliproxy-rs.sh     # on FreeBSD with Rust/cmake/libclang/perl
sh scripts/build-pkg.sh
```

| Path | Description |
| --- | --- |
| `src/etc/` | `rc.d`, boot syshook, `plugins.inc.d` service/syslog hooks. |
| `src/opnsense/mvc/app/models/OPNsense/CliProxyApi/` | `General`, `ClientKey` models, menu, ACL, migration. |
| `src/opnsense/mvc/app/controllers/OPNsense/CliProxyApi/` | Index + API controllers (`General`, `ClientKey`, `Service`, `Management`), forms. |
| `src/opnsense/mvc/app/library/OPNsense/CliProxyApi/` | `ManagementClient`, `Capabilities`, `OAuthProviders`, `ProviderCatalog`. |
| `src/opnsense/mvc/app/views/OPNsense/CliProxyApi/` | Volt admin console. |
| `src/opnsense/scripts/OPNsense/CliProxyApi/` | Apply, service runner, stats, logs, OAuth helper, auth-file scripts. |
| `src/opnsense/service/` | configd actions, Jinja templates (`config.yaml`, `rc.conf.d`), Syslog filter. |
| `src/opnsense/www/js/widgets/` | Dashboard widget. |
| `scripts/` | Go binary fetch/verify, Rust build, `.pkg` build/stage, SSH deploy, uninstall. |
| `tests/` | PHP unit/XML/tooling/capability checks. |

## Uninstall

```sh
pkg delete os-cliproxyapi
```

For source/SSH installs:

```sh
sh scripts/uninstall.sh           # removes plugin files and all three binaries, keeps state/config
sh scripts/uninstall.sh --purge   # also removes /usr/local/etc/cliproxyapi, /var/db/cliproxyapi, /var/log/cliproxyapi
```

## TrueNAS / Docker

Also packaged as a TrueNAS SCALE app in [`truenas-packages`](https://github.com/hongkongkiwi-selfhosted/truenas-packages/tree/main/apps/cliproxyapi), using the upstream `eceasy/cli-proxy-api` image.

## Related OPNsense Plugins

Part of [`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted): [`opnsense-packages`](https://github.com/hongkongkiwi-selfhosted/opnsense-packages), [`os-proxycheap`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-proxycheap), [`os-stealth-tunnels`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-stealth-tunnels).

## License

BSD-2-Clause for this plugin — see [LICENSE](LICENSE). Bundled binaries are MIT-licensed (CLIProxyAPI, CLIProxyAPIPlus, cliproxy-rs); license files and cliproxy-rs NOTICE are installed under `/usr/local/share/doc/cliproxyapi/`. See [CHANGELOG.md](CHANGELOG.md), [CONTRIBUTING.md](CONTRIBUTING.md), and [SECURITY.md](SECURITY.md).
