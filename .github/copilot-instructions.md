# AGENTS.md — OPNsense CLIProxyAPI (`os-cliproxyapi`)

## Architecture
- **OPNsense MVC Plugin (`src/opnsense/mvc/`):** PHP 8 + Volt + XML models under
  `OPNsense\CliProxyApi` (`General`, `ClientKey`), API controllers (`General`, `ClientKey`,
  `Service`), forms, `IndexController` sections (overview, keys, providers, settings,
  diagnostics), and library `OAuthProviders`.
- **Service integration:** `src/etc/rc.d/cliproxyapi` runs `/usr/sbin/daemon
  -f -S -T cliproxyapi` around `scripts/OPNsense/CliProxyApi/run_service.sh`; boot
  `rc.syshook.d/start/90-cliproxyapi`; `plugins.inc.d/cliproxyapi.inc` registers service
  and syslog `cliproxyapi`.
- **Config generation:** OPNsense Jinja templates under
  `src/opnsense/service/templates/OPNsense/CliProxyApi/` render `/etc/rc.conf.d/cliproxyapi`
  and `/usr/local/etc/cliproxyapi/config.yaml` (`config-version: 8`). Extra YAML is appended
  verbatim; Custom mode points rc.conf `cliproxyapi_config` at `custom_config_path`.
- **Both variants bundled:** `/usr/local/bin/cliproxyapi` (router-for-me/CLIProxyAPI) and
  `/usr/local/bin/cliproxyapi-plus` (kaitranntt/CLIProxyAPIPlus). Selected by
  `cliproxyapi_variant` / `cliproxyapi_binary` in rc.conf from the `variant` model field.
- **State paths:** auth dir `/var/db/cliproxyapi/auths` (mode 0700), working dir
  `/var/db/cliproxyapi`, config `/usr/local/etc/cliproxyapi/config.yaml` (mode 0600),
  upstream versions `/usr/local/share/cliproxyapi/upstream-versions.json`, OAuth login log
  `/var/log/cliproxyapi/oauth-login.log`.
- **Tooling:** `scripts/fetch-binaries.sh` downloads + SHA-256-verifies upstream FreeBSD
  amd64 tarballs; `scripts/build-pkg.sh` bundles both binaries and stages `os-cliproxyapi`;
  `scripts/deploy.sh` / `scripts/uninstall.sh` for source installs.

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

# Fetch upstream binaries + build/stage package
sh scripts/fetch-binaries.sh
sh scripts/build-pkg.sh

# Deploy to OPNsense over SSH
./scripts/deploy.sh root@192.168.1.1
```

## Non-Obvious Invariants
- **Config v8 layout** (`config-version: 8`): GUI-emitted top-level sections are `server`,
  `management`, `access`, `routing`, `requests`, `oauth`, `observability`. Extra YAML must
  not redefine those top-level keys; use Custom mode for nested overrides / `oauth.providers`.
- **Template quoting:** strings in `config.yaml` use `|tojson`; template context uses
  `OPNsense.CliProxyApi.general|keys` and `helpers.toList('OPNsense.CliProxyApi.keys.key')`.
- **Safe defaults:** `enabled` 0, `bind_host` `127.0.0.1`, port `8317`, management remote 0,
  auth dir 0700, config 0600, no secrets logged or returned to the browser.
- **OAuth login gating:** `OAuthProviders` + `oauth_login.sh` must keep the same provider →
  `--<provider>-login` mapping; Plus-only providers are rejected when variant is `main`.
- **Auth file safety:** `delete_auth_file.php` accepts only `^[A-Za-z0-9._-]+\.json$`,
  requires it to resolve inside the auth dir, and only `auth_files.php` (metadata only) lists.
- **Menu/ACL naming:** `Services → CLIProxyAPI` leaves are prefixed
  `CliProxyApiOverview/Keys/Providers/Settings/Diagnostics`; URLs `/ui/cliproxyapi/...`,
  `/api/cliproxyapi/...`; ACL id `page-services-cliproxyapi`.
- **Service stop** must also terminate any background OAuth login pid
  (`/var/run/cliproxyapi-oauth.pid`).
