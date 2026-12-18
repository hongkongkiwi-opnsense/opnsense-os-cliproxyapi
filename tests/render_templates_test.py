#!/usr/bin/env python3
"""Render OPNsense Jinja templates with mock config nodes and validate YAML/rc output."""
import pathlib
import sys

from jinja2 import Environment
import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
TPL = ROOT / "src/opnsense/service/templates/OPNsense/CliProxyApi"


def fail(msg: str) -> None:
    print(f"FAIL: {msg}", file=sys.stderr)
    raise SystemExit(1)


class Node:
    def __init__(self, data):
        self._data = data

    def get(self, key, default=None):
        return self._data.get(key, default)

    def __getattr__(self, key):
        if key.startswith("_"):
            raise AttributeError(key)
        if key in self._data:
            return self._data[key]
        raise AttributeError(key)

    def __str__(self):
        return str(self._data)


class Helpers:
    def __init__(self, keys=None, exists=True):
        self.keys = keys or []
        self._exists = exists

    def toList(self, path):
        if path == "OPNsense.CliProxyApi.keys.key":
            return [Node(k) for k in self.keys]
        return []

    def exists(self, path):
        return self._exists


BASE = dict(
    enabled="1", variant="main", config_mode="managed", bind_host="0.0.0.0", port="8317",
    server_id="abc-123", max_request_body_bytes="1048576", response_compression_enabled="1",
    response_compression_min_bytes="2048", github_token="ghp_test", trusted_proxies="127.0.0.1, 192.0.2.0/24",
    shutdown_timeout="5", tls_enable="1", tls_cert="/etc/ssl/cert.pem", tls_key="/etc/ssl/key.pem",
    commercial_mode="0", management_allow_remote="1", management_secret_key="s3cr3t",
    management_disable_control_panel="0", management_disable_auto_update_panel="1",
    oauth_auth_dir="/var/db/cliproxyapi/auths", oauth_auth_auto_refresh_workers="16",
    requests_proxy_url="socks5://u:p@127.0.0.1:1080", requests_tls_handshake_timeout_seconds="0",
    requests_passthrough_headers="1", requests_nonstream_keepalive_interval="0",
    routing_strategy="weighted-round-robin", routing_session_affinity="1",
    routing_session_affinity_ttl="2h", routing_force_model_prefix="0",
    routing_retry_request_retry="3", routing_retry_max_retry_credentials="0",
    routing_retry_max_retry_interval="30", routing_cooldown_disable_cooling="0",
    routing_cooldown_save_cooldown_status="1", routing_cooldown_transient_error_cooldown_seconds="-1",
    routing_cooldown_status_code="529", logs_debug="0", logs_logging_to_file="1",
    logs_logs_max_total_size_mb="50", logs_error_logs_max_files="10", logs_request_log="0",
    usage_statistics_enabled="1", usage_redis_usage_queue_retention_seconds="60",
    pprof_enable="1", pprof_addr="127.0.0.1:8316",
    extra_yaml=(
        "api-keys:\n"
        "  openai-compatibility:\n"
        "    - name: test\n"
        "      base-url: https://example.com/v1\n"
        "      keys:\n"
        "        - api-key: sk-test\n"
    ),
)


def ctx(g, keys=None, exists=True):
    return {
        "OPNsense": Node({"CliProxyApi": Node({"general": Node(g), "keys": Node({})})}),
        "helpers": Helpers(keys, exists),
    }


def render(name, context):
    text = (TPL / name).read_text()
    return Environment().from_string(text).render(**context)


def main():
    # 1. Full config rendering for main.
    keys = [
        {"enabled": "1", "key": "cpa_abc123", "description": "d1"},
        {"enabled": "0", "key": "disabled-key", "description": "off"},
        {"enabled": "1", "key": 'key with "quote"', "description": "quoted"},
    ]
    cfg = render("config.yaml", ctx(BASE, keys))
    doc = yaml.safe_load(cfg)
    if doc.get("config-version") != 8:
        fail("config-version missing or not 8")
    if doc["server"]["host"] != "0.0.0.0" or doc["server"]["port"] != 8317:
        fail("server host/port mismatch")
    if doc["server"]["server-id"] != "abc-123":
        fail("server-id mismatch")
    if doc["server"]["trusted-proxies"] != ["127.0.0.1", "192.0.2.0/24"]:
        fail("trusted-proxies list mismatch")
    if doc["server"]["tls"]["enable"] is not True:
        fail("tls enable mismatch")
    if doc["management"]["secret-key"] != "s3cr3t" or doc["management"]["allow-remote"] is not True:
        fail("management mapping mismatch")
    if doc["access"]["api-keys"] != ["cpa_abc123", 'key with "quote"']:
        fail("api-keys list mismatch")
    if doc["routing"]["strategy"] != "weighted-round-robin":
        fail("routing strategy mismatch")
    if doc["routing"]["cooldown"]["transient-error-cooldown-seconds"] != -1:
        fail("negative cooldown mismatch")
    if doc["observability"]["logs"]["logging-to-file"] is not True:
        fail("logging-to-file mismatch")
    if "pprof" not in doc["observability"]:
        fail("pprof missing for main variant")
    if doc["api-keys"]["openai-compatibility"][0]["name"] != "test":
        fail("extra YAML not appended")

    # 2. Empty defaults/minimal.
    gmin = dict(BASE, enabled="0", variant="main", config_mode="managed", extra_yaml="", trusted_proxies="",
                tls_enable="0", tls_cert="", tls_key="", management_secret_key="", github_token="",
                server_id="", routing_strategy="round-robin")
    doc2 = yaml.safe_load(render("config.yaml", ctx(gmin, [])))
    if doc2["access"]["api-keys"] != [] or doc2["server"]["trusted-proxies"] != []:
        fail("empty lists not rendered as []")
    if "api-keys" in doc2 or "server-id" in doc2["server"]:
        fail("unexpected empty optional sections")
    if "secret-key" in doc2["management"]:
        fail("empty management secret should be omitted")

    # 3. rs variant: soonest-reset allowed, pprof omitted.
    grs = dict(BASE, variant="rs", routing_strategy="soonest-reset")
    doc3 = yaml.safe_load(render("config.yaml", ctx(grs, [])))
    if doc3["routing"]["strategy"] != "soonest-reset":
        fail("rs soonest-reset not preserved")
    if "pprof" in doc3["observability"]:
        fail("pprof should be omitted for rs")
    if "response-compression" in doc3["server"] or "shutdown-timeout" in doc3["server"]:
        fail("newer server keys should be omitted for rs")
    if "status-code" in doc3["routing"]["cooldown"]:
        fail("newer cooldown status-code should be omitted for rs")

    # 4. non-rs variant: soonest-reset coerced to round-robin.
    gmain = dict(BASE, variant="main", routing_strategy="soonest-reset")
    doc4 = yaml.safe_load(render("config.yaml", ctx(gmain, [])))
    if doc4["routing"]["strategy"] != "round-robin":
        fail("soonest-reset should be guarded to round-robin on main")

    # 5. rc.conf rendering for all variants + modes.
    rc_main = render("cliproxyapi", ctx(BASE, []))
    for line in ["cliproxyapi_enable=\"YES\"", "cliproxyapi_variant=\"main\"",
                 "cliproxyapi_binary=\"/usr/local/bin/cliproxyapi\"",
                 "cliproxyapi_config=\"/usr/local/etc/cliproxyapi/config.yaml\"",
                 "cliproxyapi_auth_dir=\"/var/db/cliproxyapi/auths\""]:
        if line not in rc_main:
            fail(f"main rc.conf missing {line}")
    rc_plus = render("cliproxyapi", ctx(dict(BASE, variant="plus"), []))
    if 'cliproxyapi_binary="/usr/local/bin/cliproxyapi-plus"' not in rc_plus:
        fail("plus rc.conf binary mismatch")
    rc_rs = render("cliproxyapi", ctx(dict(BASE, variant="rs", config_mode="custom",
                                           custom_config_path="/usr/local/etc/cliproxyapi/custom.yaml"), []))
    for line in ["cliproxyapi_variant=\"rs\"", "cliproxyapi_binary=\"/usr/local/bin/cliproxy-rs\"",
                 "cliproxyapi_config=\"/usr/local/etc/cliproxyapi/custom.yaml\""]:
        if line not in rc_rs:
            fail(f"rs/custom rc.conf missing {line}")
    rc_off = render("cliproxyapi", ctx(dict(BASE, enabled="0"), []))
    if 'cliproxyapi_enable="NO"' not in rc_off:
        fail("disabled rc.conf mismatch")

    print("OK: OPNsense templates rendered and validated (main/plus/rs).")


if __name__ == "__main__":
    main()
