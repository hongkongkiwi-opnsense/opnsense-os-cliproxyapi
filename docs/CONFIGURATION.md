# CLIProxyAPI configuration reference (`os-cliproxyapi`)

This plugin manages CLIProxyAPI / CLIProxyAPIPlus (`config-version: 8`) on OPNsense.
Configuration is rendered from the OPNsense model (`//OPNsense/CliProxyApi/general`) and
client keys (`//OPNsense/CliProxyApi/keys`) into `/usr/local/etc/cliproxyapi/config.yaml`.

## Files and directories

| Path | Purpose |
| --- | --- |
| `/usr/local/etc/cliproxyapi/config.yaml` | Managed config rendered by OPNsense templates. |
| `/usr/local/etc/cliproxyapi/config.custom.yaml` | Default path for **Custom** config mode (not overwritten by templates). |
| `/etc/rc.conf.d/cliproxyapi` | Generated rc.conf variables: enabled, variant, binary, config path, auth dir. |
| `/var/db/cliproxyapi` | Service working directory (logs when file logging is on). |
| `/var/db/cliproxyapi/auths` | OAuth credential JSON files (`oauth.auth-dir`), mode `0700`. |
| `/var/log/cliproxyapi/oauth-login.log` | Output of the GUI OAuth login helper. |
| `/usr/local/share/cliproxyapi/upstream-versions.json` | Bundled upstream versions (`main`, `plus`, tags). |
| `/usr/local/share/examples/cliproxyapi/config.example.yaml` | Upstream example config for reference. |
| `/usr/local/share/doc/cliproxyapi/LICENSE-*` | Upstream MIT license notices. |

## GUI field → config.yaml mapping

| GUI field | config.yaml path | Default |
| --- | --- | --- |
| Bind Host | `server.host` | `127.0.0.1` |
| Listen Port | `server.port` | `8317` |
| Server ID (optional) | `server.server-id` (omitted if empty) | `""` |
| Max Request Body Bytes | `server.max-request-body-bytes` | `0` |
| Response Compression | `server.response-compression.enabled` / `.min-bytes` | `true` / `1024` |
| GitHub Token | `server.github-token` (omitted if empty) | `""` |
| Trusted Proxies (CSV) | `server.trusted-proxies` list | `[]` |
| Graceful Shutdown Timeout | `server.shutdown-timeout` | `0` |
| Enable TLS / Cert / Key | `server.tls.enable` / `.cert` / `.key` | `false` / `""` |
| Commercial Mode | `server.commercial-mode` | `false` |
| Management Allow Remote | `management.allow-remote` | `false` |
| Management Secret Key | `management.secret-key` (omitted if empty) | `""` |
| Disable Control Panel | `management.disable-control-panel` | `false` |
| Disable Auto-Update Panel | `management.disable-auto-update-panel` | `false` |
| Client API Keys grid | `access.api-keys` list (enabled keys only) | `[]` |
| OAuth Auth Directory | `oauth.auth-dir` | `/var/db/cliproxyapi/auths` |
| Auth Auto-Refresh Workers | `oauth.auth-auto-refresh-workers` | `16` |
| Upstream Proxy URL | `requests.proxy-url` | `""` |
| TLS Handshake Timeout | `requests.tls-handshake-timeout-seconds` | `0` |
| Passthrough Upstream Headers | `requests.passthrough-headers` | `false` |
| Non-Stream Keepalive Interval | `requests.nonstream-keepalive-interval` | `0` |
| Routing Strategy | `routing.strategy` | `round-robin` |
| Session Affinity / TTL | `routing.session-affinity` / `.session-affinity-ttl` | `false` / `1h` |
| Force Model Prefix | `routing.force-model-prefix` | `false` |
| Request Retry Rounds | `routing.retry.request-retry` | `3` |
| Max Retry Credentials | `routing.retry.max-retry-credentials` | `0` |
| Max Retry Interval | `routing.retry.max-retry-interval` | `30` |
| Disable Cooldown | `routing.cooldown.disable-cooling` | `false` |
| Persist Cooldown Status | `routing.cooldown.save-cooldown-status` | `false` |
| Transient Error Cooldown | `routing.cooldown.transient-error-cooldown-seconds` | `0` |
| All-Cooling Status Code | `routing.cooldown.status-code` | `0` |
| Debug Logging | `observability.logs.debug` | `false` |
| Log to Rotating Files | `observability.logs.logging-to-file` | `false` |
| Max Total Log Size (MB) | `observability.logs.logs-max-total-size-mb` | `0` |
| Max Error Log Files | `observability.logs.error-logs-max-files` | `10` |
| Request Logging | `observability.logs.request-log` | `false` |
| Usage Statistics | `observability.usage.usage-statistics-enabled` | `false` |
| Usage Queue Retention | `observability.usage.redis-usage-queue-retention-seconds` | `60` |
| pprof Debug Server / Address | `observability.pprof.enable` / `.addr` | `false` / `127.0.0.1:8316` |
| Extra YAML | appended verbatim to the end of `config.yaml` | `""` |

## Managed mode: Extra YAML

The template already emits these top-level sections:

`server`, `management`, `access`, `routing`, `requests`, `oauth`, `observability`.

Extra YAML is appended verbatim at the bottom. Use it to add other top-level sections,
which are not emitted by the form:

- `api-keys` — upstream provider groups (Gemini, Vertex, Codex, Claude, xAI, Meta, `openai-compatibility`, `interactions`, …)
- `models` — catalog source overrides
- `client` — Codex/Claude client compatibility options
- `upstream` — Codex/Claude/xAI/Meta upstream options
- `multimedia` — image/video behavior
- `plugins` — dynamic plugin host settings
- `credentials` — concurrency / observation contracts

YAML top-level keys must be unique. Do not repeat `server`, `management`, `access`,
`routing`, `requests`, `oauth` or `observability` inside Extra YAML — use **Custom** mode
if you need to override those sections or nested options like `oauth.providers`.

### Example: OpenAI-compatible upstreams

```yaml
api-keys:
  openai-compatibility:
    - name: openrouter
      base-url: https://openrouter.ai/api/v1
      keys:
        - api-key: sk-or-v1-xxxxxxxx
      models:
        - name: moonshotai/kimi-k2:free
          alias: kimi-k2
    - name: local-llama
      base-url: http://192.168.1.50:8080/v1
      keys:
        - api-key: not-needed
      models:
        - name: llama-3.3-70b
          alias: llama
```

### Example: Native provider API keys

```yaml
api-keys:
  claude:
    - name: claude-api
      keys:
        - api-key: sk-ant-xxxx
  codex:
    - name: codex-api
      keys:
        - api-key: sk-xxxx
  gemini:
    - name: gemini-api
      keys:
        - api-key: AIzaSyxxxx
```

### Example: Plugins

```yaml
plugins:
  enabled: true
  dir: "plugins"
  configs:
    example:
      enabled: true
```

## Custom mode: standalone config.yaml

Select **Config Mode → Custom** and set **Custom Config Path** (default
`/usr/local/etc/cliproxyapi/config.custom.yaml`). Create the file over SSH/SCP, e.g.:

```sh
cp /usr/local/share/examples/cliproxyapi/config.example.yaml \
   /usr/local/etc/cliproxyapi/config.custom.yaml
chmod 0600 /usr/local/etc/cliproxyapi/config.custom.yaml
vi /usr/local/etc/cliproxyapi/config.custom.yaml
configctl cliproxyapi reconfigure
```

The plugin does not overwrite custom files. Everything in the upstream v8 schema works,
including `oauth.providers`, nested `server` options, `discovery`, `kv-store`, `plugins`,
and per-credential settings.

## Management API console (in-GUI)

The OPNsense console proxies the proxy's own `/v8/management` API server-side. Requirements:

1. Set **Management Secret Key** in Settings (use **Generate Management Key** or any strong value) and **Save & Apply**.
2. Keep the service running with the configured bind host/port.
3. `management.allow-remote` can stay off — the plugin calls from the firewall itself, including loopback when bound to `0.0.0.0`/wildcard.

The management key is never sent to the browser. All browser requests go through OPNsense ACL-protected `/api/cliproxyapi/management/*` endpoints.

| GUI page | Management API routes used |
| --- | --- |
| Overview | `GET /config/server/port`, `GET /credentials`, `GET /config/api-keys`, `GET /server/latest-version` (GitHub fallback per variant), `GET /v1/models` health test |
| Providers | `GET/PUT/DELETE /config/api-keys/<provider>`, `GET/PUT /config/oauth/model-alias`, `GET /routing/model-definitions/<channel>` |
| OAuth & Credentials | `GET /oauth/auth-url`, `GET /oauth/status`, `DELETE /oauth/session`, `POST /oauth/callback`, `POST /oauth/siwc/bind`, `GET /credentials`, `PATCH /credentials/status`, `POST /credentials/refresh`, `POST /credentials/verify`, `DELETE /credentials`, `POST /credentials`, `GET /credentials/download`, `PATCH /credentials/fields`, `GET /credentials/models`, `POST /routing/cooldown/reset`, `POST /oauth/import?provider=vertex` |
| API Keys | OPNsense model → template (`access.api-keys`) |
| Advanced Config | `GET/PUT /config.yaml`, `GET/PUT/PATCH/DELETE /config/<path>`, `GET /plugins`, `DELETE /plugins/<id>`, `GET /plugins/store`, `POST /plugins/store/<id>/install` |
| Diagnostics | `GET/DELETE /observability/logs`, `GET /observability/logs/errors`, `GET /observability/usage/api-keys` |

The arbitrary `POST /requests/api-call` endpoint is intentionally not exposed in the GUI (it can call arbitrary URLs with stored credentials; use the Management API directly if required).

### Variant capability matrix

| Feature | `main` (Go) | `plus` (Go fork) | `rs` (Rust) |
| --- | --- | --- | --- |
| v8 config / credentials / client routes | yes | yes | yes (parity target v8.0.35) |
| v8 Management API console | yes | yes | yes (except `server/latest-version`; UI falls back to GitHub) |
| Provider API key groups | all | all | all listed providers |
| OAuth login providers | Claude, Codex, Antigravity, Kimi, xAI, Copilot, Devin, Meta, Google Ultra | main + Qoder, Cursor, Kiro, GitLab, iFlow, Kilo, CodeBuddy, GitHub Copilot, etc. | Claude, Codex, Antigravity, Kimi, xAI, Devin, Meta only |
| pprof endpoint | yes | yes | no (settings omitted/preserved-but-ignored) |
| WebRTC live media relay | in Go build | in Go build | absent from standard release build |
| Plugins / plugin store | full | full | partial |
| Newer Go v8.0.36+ settings | yes | yes | accepted + preserved, mostly ignored |
| Built-in dashboard | downloadable panel at `/management.html` | downloadable panel | embedded at `/management.html` |
| Routing strategies | round-robin, weighted-round-robin, fill-first | same | same + `soonest-reset` (default when unset; template pins `round-robin` unless `rs`) |

`cliproxy-rs` is compiled from source for FreeBSD (no upstream FreeBSD release). Settings it ignores are still valid YAML and survive reloads; the Settings page lists them in the capability warning. Generated YAML for `rs` omits `pprof`, `server.response-compression`, `server.shutdown-timeout` and `routing.cooldown.status-code` to avoid v8.0.35 migration warnings; main/plus emit them normally.

### Logging paths

OPNsense's Syslog template routes the `cliproxyapi` program filter to
`/var/log/cliproxyapi/cliproxyapi_YYYYMMDD.log`; the Diagnostics service-log viewer reads
that latest file first and falls back to `/var/log/system/latest.log`. CLI OAuth helper log is
`/var/log/cliproxyapi/oauth-login.log`; optionally enabled rotating proxy logs live under
`/var/db/cliproxyapi/logs/`.

### Built-in dashboard vs OPNsense console

`cliproxy-rs` embeds a full dashboard at `http://<host>:<port>/management.html`; Go variants can serve a downloaded control panel at the same path. The Overview page includes a link when the control panel is enabled. Access from another machine requires the proxy bound beyond loopback, `management.allow-remote: true`, a firewall rule and the management key (or use an SSH tunnel).

If you want the built-in dashboard to be the source of truth, switch **Config Mode** to **Custom** (e.g. `/usr/local/etc/cliproxyapi/config.custom.yaml`) so OPNsense template reloads do not overwrite its edits. In **Managed** mode, edits made through the built-in dashboard or raw YAML editor persist until the next **Save & Apply**/template reload, which regenerates `config.yaml` from the OPNsense model.

### OAuth login helper and manual callback

The OAuth page uses the v8 Management API first:

- **Start OAuth Login** calls `GET /oauth/auth-url?provider=<id>&is_webui=true`, shows the URL/device code/state, and polls `GET /oauth/status`.
- **Manual callback** accepts the full callback URL from the browser address bar (even if the loopback page did not load) and posts it to `POST /oauth/callback` (`redirect_url`). This also handles SIWC bind callbacks.
- **Cancel Login** calls `DELETE /oauth/session`.
- **CLI login helper** remains available as a fallback (`--<provider>-login --no-browser`, output in `/var/log/cliproxyapi/oauth-login.log`) for Plus-only providers and `codex-device`; provider mapping is gated per variant (`rs` rejects Copilot, Google Ultra and Plus-only providers).

## OAuth credentials and login helper

- CLIProxyAPI stores OAuth credential JSON files in `oauth.auth-dir`
  (`/var/db/cliproxyapi/auths` by default). The directory is `0700` (root only).
- The **Providers & Auth** page starts login flows via
  `/usr/local/opnsense/scripts/OPNsense/CliProxyApi/oauth_login.sh <provider>`, which maps
  provider IDs to `--<provider>-login` flags and runs the selected binary in the background
  with `--no-browser`.
- Output (login URL / device code) is written to `/var/log/cliproxyapi/oauth-login.log` and
  shown in the GUI. Browser callbacks target firewall loopback; forward the callback port
  over SSH if needed (`ssh -L <port>:127.0.0.1:<port> root@router`).
- Providers available depend on the selected variant (`main` vs `plus`); the script rejects
  Plus-only providers when the main binary is active.
- The GUI lists auth files using metadata only (filename, type, account, size, mtime,
  disabled flag). Tokens are never sent to the browser.

### Manual login via SSH (alternative)

```sh
# Example: Claude OAuth against the managed config
/usr/local/bin/cliproxyapi --config /usr/local/etc/cliproxyapi/config.yaml \
  --claude-login --no-browser

# Example: Codex device code flow (Plus or main)
/usr/local/bin/cliproxyapi-plus --config /usr/local/etc/cliproxyapi/config.yaml \
  --codex-device-login --no-browser
```

## Client access examples

```sh
# List models (requires an enabled client API key from the API Keys page)
curl -s http://192.168.1.1:8317/v1/models \
  -H "Authorization: Bearer cpa_xxxxxxxx"

# OpenAI Chat Completions
curl -s http://192.168.1.1:8317/v1/chat/completions \
  -H "Authorization: Bearer cpa_xxxxxxxx" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-sonnet-4-5","messages":[{"role":"user","content":"hello"}]}'
```

Claude Code / OpenAI SDKs can point their base URL at `http://<firewall>:8317` (or `/v1`
where the client expects it) and use a client API key. Provider OAuth files and upstream API
keys stay on the firewall.

## Firewall and exposure

- Default **Bind Host** is `127.0.0.1`, so the gateway is not reachable until you change it.
- Set **Bind Host** to `0.0.0.0` (IPv4 + IPv6) or a specific firewall LAN IP, then add a
  firewall rule allowing TCP to **Listen Port** (default `8317`) from trusted LAN/VLANs.
- For TLS, set **Enable TLS** and provide certificate/key paths readable by the root-run
  service (e.g. an OPNsense ACME certificate path), then use `https://`.
- Keep **Management API: Allow Remote** off unless you need the management API from other
  hosts; if enabled, use a strong **Management Secret Key** and restrict firewall access.
- Syslog filter `cliproxyapi` captures daemon output; service status is visible in
  **Services → CLIProxyAPI** and **System → Diagnostics → Services**.

## Troubleshooting

| Symptom | Checks |
| --- | --- |
| Service stops immediately | Diagnostics → Service Log; check config path exists (`configctl cliproxyapi stats`), binary selected exists, YAML validity (try `cli-proxy-api --config ...` no; use upstream logs). |
| Test Endpoint returns 401 | Add an enabled client API key on **API Keys**, or check CLIProxyAPI's `access.api-keys` behavior. |
| Test Endpoint connection refused | Service must be running and listening on the configured host/port; check TLS scheme and bind host (127.0.0.1 vs LAN IP). |
| OAuth login URL never appears | Check `/var/log/cliproxyapi/oauth-login.log`; ensure the provider is supported by the selected variant. |
| Plus-only provider errors | Switch **Variant** to `CLIProxyAPIPlus` under Settings and **Save & Apply**. |
| Extra YAML ignored/parse error | Verify indentation and do not duplicate top-level keys emitted by the form; use Custom mode for nested overrides. |
