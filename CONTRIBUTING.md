# Contributing to OPNsense CLIProxyAPI

Thanks for helping improve `os-cliproxyapi`. Bug reports, docs fixes, tests and pull
requests are welcome.

## Repository Layout

| Path | Description |
| --- | --- |
| `src/etc/` | `rc.d`, boot syshook and `plugins.inc.d` service/syslog hooks. |
| `src/opnsense/mvc/` | MVC models, API controllers (`General`, `ClientKey`, `Service`, `Management`), forms, Volt UI, library classes (`ManagementClient`, `Capabilities`, `OAuthProviders`, `ProviderCatalog`). |
| `src/opnsense/scripts/OPNsense/CliProxyApi/` | Config apply, service runner, stats, logs, OAuth login and auth-file helpers. |
| `src/opnsense/service/` | `actions.d` configd actions, Jinja templates, Syslog filter. |
| `src/opnsense/www/js/widgets/` | Dashboard widget + metadata. |
| `scripts/` | Upstream binary fetch/verify, `.pkg` staging, SSH deploy, uninstall. |
| `tests/` | PHP unit + XML/tooling checks. |
| `.github/` | CI workflow, issue forms, PR template. |

## Local Development Checks

```sh
# 1. PHP syntax check across src + tests
find src tests -name '*.php' -print0 | xargs -0 -n1 php -l

# 2. PHP unit / XML / tooling tests
php tests/php_unit_test.php

# 3. Shell syntax checks
for f in scripts/*.sh src/etc/rc.d/* src/etc/rc.syshook.d/start/* \
         src/opnsense/scripts/OPNsense/CliProxyApi/*.sh; do
  [ -f "$f" ] || continue
  sh -n "$f"
done

# 4. XML + JSON validation
python3 - <<'PY'
import json, pathlib, xml.etree.ElementTree as ET
for p in pathlib.Path("src").rglob("*.xml"):
    ET.parse(p)
json.loads(pathlib.Path("src/opnsense/version/cliproxyapi").read_text())
print("XML/JSON OK")
PY

# 5. Fetch Go binaries, build cliproxy-rs on FreeBSD, and stage the package
sh scripts/fetch-binaries.sh
sh scripts/build-cliproxy-rs.sh
sh scripts/build-pkg.sh
```

Notes for contributors:
- The management console calls the proxy's `/v8/management` API server-side via
  `ManagementClient`; never send the management key to the browser.
- Read JSON/YAML request bodies from `Request` without the `'string'` filter (it
  HTML-escapes quotes and corrupts JSON).
- Keep OAuth provider lists, CLI flags and `Capabilities` in sync per variant (`main`,
  `plus`, `rs`). Unknown v8 API routes on `rs` should fail gracefully.
- `scripts/build-cliproxy-rs.sh` needs Rust >= 1.88, cmake, clang/libclang (bindgen) and
  perl on FreeBSD; CI installs these packages and builds in a FreeBSD 14.2 VM.

## Pull Request Checklist

- Keep changes focused; avoid unrelated formatting/refactors.
- Update `tests/php_unit_test.php` when adding models/endpoints/actions.
- Update `CHANGELOG.md` and `README.md` / `docs/CONFIGURATION.md` for user-visible changes.
- Never commit real API keys, OAuth tokens or personal IPs.
- Confirm shell scripts are executable in git (`chmod +x`, index mode `100755`).
- Maintain safe defaults: service off by default, loopback bind default, secrets mode `0600`,
  auth/state dirs `0700`.
- Note the OPNsense/FreeBSD release you tested on in the PR description.
