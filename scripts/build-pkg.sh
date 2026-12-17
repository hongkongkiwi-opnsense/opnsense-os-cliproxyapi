#!/bin/sh
# Build a native FreeBSD/OPNsense .pkg archive (os-cliproxyapi-<version>.pkg).
# Run on FreeBSD/OPNsense (uses `pkg create`), or stage the package tree on macOS/Linux.
# Requires both binaries from scripts/fetch-binaries.sh in dist/.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEFAULT_ABI="$(pkg config ABI 2>/dev/null || echo FreeBSD:14:amd64)"
ABI="${CLIPROXYAPI_ABI:-${DEFAULT_ABI}}"
DEFAULT_VERSION="$(awk -F= '/^PLUGIN_VERSION/ {gsub(/[ \t]/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo 1.0.0)"
VERSION="${CLIPROXYAPI_PLUGIN_VERSION:-${DEFAULT_VERSION:-1.0.0}}"
STAGE="$REPO_ROOT/dist/pkg-stage"
OUT_DIR="$REPO_ROOT/dist"

MAIN_BIN="$REPO_ROOT/dist/cliproxyapi-freebsd-amd64"
PLUS_BIN="$REPO_ROOT/dist/cliproxyapi-plus-freebsd-amd64"
if [ ! -f "$MAIN_BIN" ] || [ ! -f "$PLUS_BIN" ]; then
    echo "ERROR: dist/cliproxyapi-freebsd-amd64 and dist/cliproxyapi-plus-freebsd-amd64 are required. Run scripts/fetch-binaries.sh first." >&2
    exit 1
fi

MAIN_TAG="unknown"
MAIN_UPSTREAM_VERSION="unknown"
PLUS_TAG="unknown"
PLUS_UPSTREAM_VERSION="unknown"
if [ -f "$REPO_ROOT/dist/upstream-versions.env" ]; then
    . "$REPO_ROOT/dist/upstream-versions.env"
    MAIN_TAG="${CLIPROXYAPI_TAG:-unknown}"
    MAIN_UPSTREAM_VERSION="${CLIPROXYAPI_VERSION:-unknown}"
    PLUS_TAG="${CLIPROXYAPIPLUS_TAG:-unknown}"
    PLUS_UPSTREAM_VERSION="${CLIPROXYAPIPLUS_VERSION:-unknown}"
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/usr/local/bin" "$STAGE/usr/local/share/cliproxyapi" \
         "$STAGE/usr/local/share/examples/cliproxyapi" \
         "$STAGE/usr/local/share/doc/cliproxyapi" "$OUT_DIR"

cp -R "$REPO_ROOT/src/etc" "$REPO_ROOT/src/opnsense" "$STAGE/usr/local/"
install -m 0755 "$MAIN_BIN" "$STAGE/usr/local/bin/cliproxyapi"
install -m 0755 "$PLUS_BIN" "$STAGE/usr/local/bin/cliproxyapi-plus"

chmod 0755 \
    "$STAGE/usr/local/etc/rc.d/cliproxyapi" \
    "$STAGE/usr/local/etc/rc.syshook.d/start/90-cliproxyapi" \
    "$STAGE/usr/local/opnsense/scripts/OPNsense/CliProxyApi/"* 2>/dev/null || true

if [ -f "$REPO_ROOT/dist/cliproxyapi-config.example.yaml" ]; then
    install -m 0644 "$REPO_ROOT/dist/cliproxyapi-config.example.yaml" \
        "$STAGE/usr/local/share/examples/cliproxyapi/config.example.yaml"
fi
if [ -f "$REPO_ROOT/dist/LICENSE-CLIProxyAPI" ]; then
    install -m 0644 "$REPO_ROOT/dist/LICENSE-CLIProxyAPI" "$STAGE/usr/local/share/doc/cliproxyapi/LICENSE-CLIProxyAPI"
fi
if [ -f "$REPO_ROOT/dist/LICENSE-CLIProxyAPIPlus" ]; then
    install -m 0644 "$REPO_ROOT/dist/LICENSE-CLIProxyAPIPlus" "$STAGE/usr/local/share/doc/cliproxyapi/LICENSE-CLIProxyAPIPlus"
fi

cat > "$STAGE/usr/local/share/cliproxyapi/upstream-versions.json" <<EOF
{"main":"$MAIN_UPSTREAM_VERSION","plus":"$PLUS_UPSTREAM_VERSION","main_tag":"$MAIN_TAG","plus_tag":"$PLUS_TAG"}
EOF
chmod 0644 "$STAGE/usr/local/share/cliproxyapi/upstream-versions.json"

(cd "$STAGE" && find usr -type f | sed 's|^|/|' | sort) > "$STAGE/plist"

cat > "$STAGE/+MANIFEST" <<EOF
name: "os-cliproxyapi"
version: "${VERSION}"
origin: "net/os-cliproxyapi"
categories: ["net"]
licenses: ["BSD2CLAUSE", "MIT"]
comment: "AI API gateway for OPNsense (CLIProxyAPI and CLIProxyAPIPlus)"
www: "https://github.com/hongkongkiwi-opnsense/opnsense-os-cliproxyapi"
maintainer: "andy@starship.nexus"
prefix: "/"
abi: "${ABI}"
desc: "OPNsense plugin that runs CLIProxyAPI (router-for-me) or CLIProxyAPIPlus (kaitranntt fork) as a managed AI API gateway. Ships both FreeBSD amd64 binaries, renders the v8 config.yaml from the GUI, manages client API keys and OAuth auth files, exposes OAuth login helpers, and integrates with configd, rc.d and syslog."
scripts: {
  post-install: "mkdir -p /var/db/cliproxyapi/auths /usr/local/etc/cliproxyapi /var/log/cliproxyapi; chmod 0700 /var/db/cliproxyapi /var/db/cliproxyapi/auths /var/log/cliproxyapi 2>/dev/null || true\nif [ -f /usr/local/etc/rc.d/configd ]; then /usr/local/etc/rc.d/configd restart; fi\nif [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/CliProxyApi; fi\nif [ -x /usr/local/sbin/configctl ]; then /usr/local/sbin/configctl template reload OPNsense/CliProxyApi >/dev/null 2>&1 || true; /usr/local/sbin/configctl template reload OPNsense/Syslog >/dev/null 2>&1 || true; /usr/local/sbin/configctl syslog reload >/dev/null 2>&1 || true; fi\nif [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_INSTALL; fi\n/usr/local/etc/rc.syshook.d/start/90-cliproxyapi >/dev/null 2>&1 || true"
  pre-deinstall: "[ -x /usr/local/etc/rc.d/cliproxyapi ] && /usr/local/etc/rc.d/cliproxyapi stop >/dev/null 2>&1 || true; rm -f /etc/rc.conf.d/cliproxyapi /var/run/cliproxyapi.pid /var/run/cliproxyapi-oauth.pid"
  post-deinstall: "if [ -f /usr/local/etc/rc.configure_plugins ]; then /usr/local/etc/rc.configure_plugins POST_DEINSTALL; fi"
}
EOF

if command -v pkg >/dev/null 2>&1 && [ "$(uname -s)" = "FreeBSD" ]; then
    pkg create -M "$STAGE/+MANIFEST" -r "$STAGE" -p "$STAGE/plist" -o "$OUT_DIR"
    ls -lh "$OUT_DIR/os-cliproxyapi-${VERSION}.pkg"
else
    echo "==> Staged FreeBSD package manifest & plist in $STAGE (run on FreeBSD with 'pkg create' to emit .pkg)"
fi
