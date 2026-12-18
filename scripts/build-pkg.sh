#!/bin/sh
# Build a native FreeBSD/OPNsense .pkg archive (os-cliproxyapi-<version>.pkg).
# Run on FreeBSD/OPNsense (uses `pkg create`), or stage the package tree on macOS/Linux.
# Requires all three binaries in dist/: Go main + plus (fetch-binaries.sh) and Rust rs (build-cliproxy-rs.sh).
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEFAULT_ABI="$(pkg config ABI 2>/dev/null || echo FreeBSD:14:amd64)"
ABI="${CLIPROXYAPI_ABI:-${DEFAULT_ABI}}"
DEFAULT_VERSION="$(awk -F= '/^PLUGIN_VERSION/ {gsub(/[ \t]/, "", $2); print $2; exit}' "$REPO_ROOT/Makefile" 2>/dev/null || echo 1.1.2)"
VERSION="${CLIPROXYAPI_PLUGIN_VERSION:-${DEFAULT_VERSION:-1.1.2}}"
STAGE="$REPO_ROOT/dist/pkg-stage"
OUT_DIR="$REPO_ROOT/dist"

MAIN_BIN="$REPO_ROOT/dist/cliproxyapi-freebsd-amd64"
PLUS_BIN="$REPO_ROOT/dist/cliproxyapi-plus-freebsd-amd64"
RS_BIN="$REPO_ROOT/dist/cliproxy-rs-freebsd-amd64"
if [ ! -f "$MAIN_BIN" ] || [ ! -f "$PLUS_BIN" ]; then
    echo "ERROR: dist/cliproxyapi-freebsd-amd64 and dist/cliproxyapi-plus-freebsd-amd64 are required. Run scripts/fetch-binaries.sh first." >&2
    exit 1
fi
if [ ! -f "$RS_BIN" ]; then
    echo "ERROR: dist/cliproxy-rs-freebsd-amd64 is required. Run scripts/build-cliproxy-rs.sh on FreeBSD first." >&2
    exit 1
fi

MAIN_TAG="unknown"
MAIN_UPSTREAM_VERSION="unknown"
PLUS_TAG="unknown"
PLUS_UPSTREAM_VERSION="unknown"
RS_TAG="unknown"
RS_UPSTREAM_VERSION="unknown"
if [ -f "$REPO_ROOT/dist/upstream-versions.env" ]; then
    . "$REPO_ROOT/dist/upstream-versions.env"
    MAIN_TAG="${CLIPROXYAPI_TAG:-unknown}"
    MAIN_UPSTREAM_VERSION="${CLIPROXYAPI_VERSION:-unknown}"
    PLUS_TAG="${CLIPROXYAPIPLUS_TAG:-unknown}"
    PLUS_UPSTREAM_VERSION="${CLIPROXYAPIPLUS_VERSION:-unknown}"
fi
if [ -f "$REPO_ROOT/dist/cliproxy-rs-version.txt" ]; then
    RS_TAG="$(tr -d ' \t\r\n' < "$REPO_ROOT/dist/cliproxy-rs-version.txt" 2>/dev/null || echo unknown)"
    [ -n "$RS_TAG" ] || RS_TAG="unknown"
    RS_UPSTREAM_VERSION="${RS_TAG#v}"
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/usr/local/bin" "$STAGE/usr/local/share/cliproxyapi" \
         "$STAGE/usr/local/share/examples/cliproxyapi" \
         "$STAGE/usr/local/share/doc/cliproxyapi" "$OUT_DIR"

cp -R "$REPO_ROOT/src/etc" "$REPO_ROOT/src/opnsense" "$STAGE/usr/local/"
install -m 0755 "$MAIN_BIN" "$STAGE/usr/local/bin/cliproxyapi"
install -m 0755 "$PLUS_BIN" "$STAGE/usr/local/bin/cliproxyapi-plus"
install -m 0755 "$RS_BIN" "$STAGE/usr/local/bin/cliproxy-rs"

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
if [ -f "$REPO_ROOT/dist/LICENSE-cliproxy-rs" ]; then
    install -m 0644 "$REPO_ROOT/dist/LICENSE-cliproxy-rs" "$STAGE/usr/local/share/doc/cliproxyapi/LICENSE-cliproxy-rs"
fi
if [ -f "$REPO_ROOT/dist/NOTICE-cliproxy-rs" ]; then
    install -m 0644 "$REPO_ROOT/dist/NOTICE-cliproxy-rs" "$STAGE/usr/local/share/doc/cliproxyapi/NOTICE-cliproxy-rs"
fi

cat > "$STAGE/usr/local/share/cliproxyapi/upstream-versions.json" <<EOF
{"main":"$MAIN_UPSTREAM_VERSION","plus":"$PLUS_UPSTREAM_VERSION","rs":"$RS_UPSTREAM_VERSION","main_tag":"$MAIN_TAG","plus_tag":"$PLUS_TAG","rs_tag":"$RS_TAG"}
EOF
cp "$STAGE/usr/local/share/cliproxyapi/upstream-versions.json" "$OUT_DIR/upstream-versions.json"
chmod 0644 "$STAGE/usr/local/share/cliproxyapi/upstream-versions.json"

(cd "$STAGE" && find usr -type f | sed 's|^|/|' | sort) > "$STAGE/plist"

cat > "$STAGE/+MANIFEST" <<EOF
name: "os-cliproxyapi"
version: "${VERSION}"
origin: "net/os-cliproxyapi"
categories: ["net"]
licenses: ["BSD2CLAUSE", "MIT"]
comment: "AI API gateway for OPNsense (CLIProxyAPI, CLIProxyAPIPlus, cliproxy-rs)"
www: "https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi"
maintainer: "andy@starship.nexus"
prefix: "/"
abi: "${ABI}"
desc: "OPNsense plugin that runs CLIProxyAPI (router-for-me), CLIProxyAPIPlus (kaitranntt fork) or cliproxy-rs (vayungodara Rust rewrite) as a managed AI API gateway. Ships all three FreeBSD amd64 binaries, renders the v8 config.yaml from the GUI, exposes the CLIProxyAPI v8 Management API console (providers, credentials/OAuth, API keys, config console, plugins, logs/usage), verifies per-variant capabilities, and integrates with configd, rc.d and syslog."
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
