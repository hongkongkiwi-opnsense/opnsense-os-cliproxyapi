# Changelog

All notable changes to `os-cliproxyapi` are documented in this file.

## [Unreleased]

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
