# Changelog

All notable changes to `os-cliproxyapi` are documented in this file.

## [Unreleased]

## [1.1.2] - 2026-12-18

### Fixed
- Service log viewer: read OPNsense's local syslog destination
  `/var/log/cliproxyapi/cliproxyapi_YYYYMMDD.log` first (the Syslog template routes
  `cliproxyapi` program messages there), falling back to `/var/log/system/latest.log`.
  Found during live OPNsense 26.7 / FreeBSD 15.1 testing.
- `cliproxy-rs` config template no longer emits newer Go v8 settings that cliproxy-rs
  (v8.0.35 target) comments out with migration warnings: `server.response-compression`,
  `server.shutdown-timeout` and `routing.cooldown.status-code` are omitted for `rs`
  (already omitted `pprof`). Main/plus output unchanged.

## [1.1.1] - 2026-12-17

### Fixed
- Reject `.` and `..` segments (and overlong paths) in the v8 config console path
  validator (`ManagementController::validConfigPath`). Caught by the new controller
  integration harness.

### Added
- `tests/management_controller_test.php`: integration harness against a mock v8 Management
  API covering status/summary/latest-version, provider groups + model aliases (including
  empty-object preservation and JSON-array validation), raw config YAML and path console
  (GET/PUT/PATCH/DELETE + JSON body validation), credential status/refresh/delete/upload/
  download/fields/models/verify, OAuth start/status/cancel/callback/SIWC/Vertex multipart,
  app logs/errors/request logs, usage, model definitions and plugin store/list/install/delete,
  plus POST-requirement enforcement. Wired into CI.

## [1.1.0] - 2026-12-17

### Added
- **Third variant `rs` (`vayungodara/cliproxy-rs`)**: FreeBSD amd64 Rust binary compiled from
  source in CI (`scripts/build-cliproxy-rs.sh`), bundled as `/usr/local/bin/cliproxy-rs`,
  selectable in Settings alongside `main` and `plus`; evidence/versions in
  `/usr/local/share/cliproxyapi/upstream-versions.json`.
- **Capability matrix** (`OPNsense\CliProxyApi\Capabilities`) surfaced in Overview, Settings
  and OAuth pages: per-variant limitations, supported routing strategies, OAuth providers,
  feature flags, hidden/marked unsupported fields (e.g. pprof on `rs`), and GitHub release
  fallback for `server/latest-version` on `rs`. Config template pins `round-robin` for
  non-`rs` when `soonest-reset` is selected and omits `pprof` on `rs`.
- **OPNsense-native v8 Management API console** via `ManagementClient` + `ManagementController`
  (server-side calls to `/v8/management` with the management secret, never exposed to browser):
  - **Providers** page: per-provider `api-keys` group JSON editor with examples/templates for
    openai-compatibility, claude, codex, gemini, interactions, vertex, xai, meta; provider
    group save/delete; OAuth model alias editor (`oauth/model-alias`); live `/v1/models`
    catalog and `/routing/model-definitions/<channel>` viewer.
  - **OAuth & Credentials** page: v8 OAuth start/status/cancel, headless callback URL paste
    (`oauth/callback`), SIWC bind; rich credentials table from `/credentials` (status,
    disable/enable, refresh one/all, verify inference, reset cooldown, models, metadata
    fields, download JSON, upload JSON, Vertex multipart import, delete/delete all);
    CLI login helper fallback retained with per-variant gating.
  - **Advanced Config** page: raw config.yaml load/save/download (`/config.yaml`), generic
    v8 config-path console (`GET/PUT/PATCH/DELETE /config/<path>`), plugin list/delete and
    plugin store list/install.
  - **Diagnostics & Logs** additions: app logs API with clear, error-log listing,
    usage-by-API-key counters, latest upstream release check, management API connectivity
    banner/cards.
  - **Overview** additions: management API/credentials/provider-group summary cards,
    capability limitation box, client connection endpoints and copyable snippets for Claude
    Code, Codex CLI, OpenAI SDK and OpenCode, built-in `/management.html` dashboard link.
- Management status banner everywhere, Settings management-key generator button, plus
  hidden unsupported fields via JS capability application.
- Updated docs: README, `docs/CONFIGURATION.md` management console/variant matrix/dashboard
  guidance, AGENTS invariants, expanded PHP/XML/tooling tests.

### Changed
- Menu now exposes **Overview, Providers, OAuth & Credentials, API Keys, Advanced Config,
  Settings, Diagnostics & Logs** (previous OAuth/Providers URL repurposed: OAuth flows now
  live at `/ui/cliproxyapi/index/auth`, upstream API keys at `.../providers`).
- Build workflow installs FreeBSD Rust + cmake + perl + llvm/libclang, adds swap, builds
  the Rust binary, and raises build timeout for the BoringSSL-backed cliproxy-rs compile.
- Package metadata/description now covers all three variants; deploy/uninstall handle
  `cliproxy-rs` binary, licenses/NOTICE and version metadata.

## [1.0.0] - 2026-12-17

### Added
- Native OPNsense plugin (`os-cliproxyapi`) under **Services → CLIProxyAPI** with Overview,
  API Keys, Providers & Auth, Settings, and Diagnostics & Logs pages plus a dashboard widget.
- Dual-variant support: bundles both CLIProxyAPI (`router-for-me/CLIProxyAPI`, binary
  `/usr/local/bin/cliproxyapi`) and CLIProxyAPIPlus (`kaitranntt/CLIProxyAPIPlus`, binary
  `/usr/local/bin/cliproxyapi-plus`); variant is selected in the GUI and resolved via
  `/etc/rc.conf.d/cliproxyapi`.
- Managed v8 config rendering (`config-version: 8`) covering server/TLS/compression,
  management API, client API keys, routing/retry/cooldown, requests/proxy, OAuth auth dir,
  logging, usage and pprof settings; plus verbatim **Extra YAML** append and **Custom**
  config mode for standalone `config.yaml` management.
- Client API key grid (`OPNsense\CliProxyApi\ClientKey`) with add/edit/delete/toggle and
  random `cpa_…` key generation; enabled keys render into `access.api-keys`.
- OAuth login helper with per-variant provider allowlist and background job log
  (`/var/log/cliproxyapi/oauth-login.log`), auth-file metadata listing and deletion
  (tokens never exposed), and `OAuthProviders` registry library.
- Service integration: `rc.d` wrapper, boot syshook, `plugins.inc.d` service + syslog
  registration, configd actions (`reconfigure`, `start`, `restart`, `stop`, `status`,
  `stats`, `logs`, `oauthlogin`, `authfiles`, `deleteauthfile`), syslog filter and Jinja
  templates.
- Health check endpoint test (`/v1/models` via localhost with a configured client key),
  service stats/version reporting, and log viewers (syslog, OAuth helper, rotating files).
- Tooling: `scripts/fetch-binaries.sh` (downloads and SHA-256-verifies both upstream
  FreeBSD amd64 release assets), `scripts/build-pkg.sh` (stages `os-cliproxyapi` with both
  binaries, upstream licenses and example config), `scripts/deploy.sh`,
  `scripts/uninstall.sh`, PHP/XML/tooling tests, GitHub issue/PR templates, docs, and the
  `Test & Release` workflow (SHA-256 checkout, tests, FreeBSD 14.2 build, tagged release,
  `opnsense-packages` catalog notification).
- Documentation: full README, configuration reference (`docs/CONFIGURATION.md`), upstream
  variant notes, OAuth login guidance, firewall/exposure notes and troubleshooting.
