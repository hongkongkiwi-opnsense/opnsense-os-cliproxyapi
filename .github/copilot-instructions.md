# AGENTS.md — OPNsense CLIProxyAPI (`os-cliproxyapi`)

## Architecture
- **OPNsense MVC Plugin (`src/opnsense/mvc/`):** PHP 8 + Volt + XML models under
  `OPNsense\CliProxyApi` (`General`, `ClientKey`), API controllers (`General`, `ClientKey`,
  `Service`, `Management`), forms, `IndexController` sections (overview, providers, auth,
  keys, advanced, settings, diagnostics), and library classes (`ManagementClient`,
  `Capabilities`, `OAuthProviders`, `ProviderCatalog`).
- **Three variants bundled:** `/usr/local/bin/cliproxyapi` (router-for-me/CLIProxyAPI),
  `/usr/local/bin/cliproxyapi-plus` (kaitranntt/CLIProxyAPIPlus), `/usr/local/bin/cliproxy-rs`
  (vayungodara/cliproxy-rs). Selected by `cliproxyapi_variant` / `cliproxyapi_binary` in
  rc.conf from the `variant` model field (`main` / `plus` / `rs`).
- **Management console:** `ManagementClient` calls the proxy's v8 Management API on
  localhost/bind host using `management.secret_key` (never sent to browser).
  `ManagementController` proxies its surface through OPNsense ACL-protected endpoints.
  `ManagementController` caps inputs must use raw `Request::getPost/getQuery` without the
  `'string'` filter (OPNsense string filter HTML-escapes JSON/YAML).
- **Capability gating:** `Capabilities::forVariant()` drives UI limitations, hidden fields,
  routing strategies, OAuth providers, `latest_version` fallback and dashboard notes.
  `rs` targets CLIProxyAPI v8.0.35: no pprof/media relay/Copilot/Google Ultra/Plus-only
  OAuth, partial plugins/Home, no `server/latest-version`; config settings accepted and
  preserved but many ignored. Config template omits `pprof` for `rs` and forces
  `round-robin` if `soonest-reset` is selected on non-`rs`.
- **Service integration:** `src/etc/rc.d/cliproxyapi` runs `/usr/sbin/daemon
  -f -S -T cliproxyapi` around `scripts/OPNsense/CliProxyApi/run_service.sh`; boot
  `rc.syshook.d/start/90-cliproxyapi`; `plugins.inc.d/cliproxyapi.inc` registers service
  and syslog `cliproxyapi`.
- **Config generation:** OPNsense Jinja templates under
  `src/opnsense/service/templates/OPNsense/CliProxyApi/` render `/etc/rc.conf.d/cliproxyapi`
  and `/usr/local/etc/cliproxyapi/config.yaml` (`config-version: 8`). Extra YAML is appended
  verbatim; Custom mode points rc.conf `cliproxyapi_config` at `custom_config_path`.
- **State paths:** auth dir `/var/db/cliproxyapi/auths` (mode 0700), working dir
  `/var/db/cliproxyapi`, config `/usr/local/etc/cliproxyapi/config.yaml` (mode 0600),
  upstream versions `/usr/local/share/cliproxyapi/upstream-versions.json`, OAuth login log
  `/var/log/cliproxyapi/oauth-login.log`.
- **Tooling:** `scripts/fetch-binaries.sh` downloads + SHA-256-verifies Go FreeBSD amd64
  tarballs; `scripts/build-cliproxy-rs.sh` compiles `cliproxy-rs` from source for FreeBSD
  (Rust + cmake + clang/libclang + perl); `scripts/build-pkg.sh` bundles all three binaries
  and stages `os-cliproxyapi`; `scripts/deploy.sh` / `scripts/uninstall.sh`.

## Commands
```sh
# PHP syntax & unit tests
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l
php tests/php_unit_test.php

# Shell syntax checks
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/* \
         src/opnsense/scripts/OPNsense/CliProxyApi/*.sh; do
  [ -f "$f" ] || continue
  sh -n "$f"
done

# Fetch/build upstream binaries + package
sh scripts/fetch-binaries.sh
sh scripts/build-cliproxy-rs.sh        # FreeBSD build host
sh scripts/build-pkg.sh

# Deploy to OPNsense over SSH
./scripts/deploy.sh root@192.168.1.1
```

## Non-Obvious Invariants
- **Config v8 layout** (`config-version: 8`): GUI-emitted top-level sections are `server`,
  `management`, `access`, `routing`, `requests`, `oauth`, `observability` (`pprof` omitted
  on `rs`). Extra YAML must not redefine those top-level keys; use Custom mode for nested
  overrides / `oauth.providers`.
- **Template quoting:** strings in `config.yaml` use `|tojson`; template context uses
  `OPNsense.CliProxyApi.general` and `helpers.toList('OPNsense.CliProxyApi.keys.key')`.
- **Safe defaults:** `enabled` 0, `bind_host` `127.0.0.1`, port `8317`, management remote 0,
  auth dir 0700, config 0600, no secrets logged or returned to the browser except explicit
  admin-triggered credential download; management key stays server-side.
- **OAuth login gating:** `OAuthProviders` + `oauth_login.sh` must keep the same provider →
  `--<provider>-login` mapping and variant gates (`main`, `plus` superset, `rs` subset
  without copilot/google-ultra/plus-only).
- **Auth file safety:** legacy `delete_auth_file.php` accepts only `^[A-Za-z0-9._-]+\.json$`,
  requires it to resolve inside the auth dir; v8 console uses credential name validation
  (single basename, no path separators/control chars) and upstream validation.
- **Management endpoints:** never send management key to the browser; never use sanitized
  `'string'` filter for JSON/YAML bodies; validate config paths `^[A-Za-z0-9._@-]+(/...)*$`,
  provider ids `^[a-z][a-z0-9-]*$`, credential names, plugin ids and channel names.
  `requests/api-call` is intentionally not exposed in the GUI.
- **Managed vs Custom mode:** built-in dashboard and raw config edits only persist in Custom
  mode; managed mode regenerates config.yaml on Apply.
- **Menu/ACL naming:** `Services → CLIProxyAPI` leaves are prefixed
  `CliProxyApiOverview/Providers/Auth/Keys/Advanced/Settings/Diagnostics`; URLs
  `/ui/cliproxyapi/...`, `/api/cliproxyapi/...`; ACL id `page-services-cliproxyapi`.
- **Service stop** must also terminate any background OAuth login pid
  (`/var/run/cliproxyapi-oauth.pid`).
