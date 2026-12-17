#!/usr/bin/env sh
# Deploy os-cliproxyapi plugin files and binaries to an OPNsense host over SSH.
# Usage: ./scripts/deploy.sh [root@192.168.1.1]
set -eu

HOST="${1:-root@192.168.1.1}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ ! -f "$REPO_ROOT/dist/cliproxyapi-freebsd-amd64" ] || [ ! -f "$REPO_ROOT/dist/cliproxyapi-plus-freebsd-amd64" ]; then
    echo "==> Go binaries missing; fetching upstream FreeBSD releases..."
    sh "$REPO_ROOT/scripts/fetch-binaries.sh"
fi
if [ ! -f "$REPO_ROOT/dist/cliproxy-rs-freebsd-amd64" ]; then
    echo "ERROR: dist/cliproxy-rs-freebsd-amd64 missing. Run scripts/build-cliproxy-rs.sh on FreeBSD (or use the published .pkg)." >&2
    exit 1
fi

CTL_DIR="$(mktemp -d /tmp/cliproxyapi-deploy.XXXXXX)"
CTL_SOCK="$CTL_DIR/ssh.sock"
SSH_OPTS="-o ControlMaster=auto -o ControlPath=$CTL_SOCK -o ControlPersist=60"
trap 'ssh -o ControlPath="$CTL_SOCK" -O exit "$HOST" >/dev/null 2>&1 || true; rm -rf "$CTL_DIR"' EXIT

echo "==> Syncing CLIProxyAPI plugin files to $HOST:/usr/local/ ..."
COPYFILE_DISABLE=1 tar --no-xattrs --no-mac-metadata --uid 0 --gid 0 --uname root --gname wheel -C "$REPO_ROOT/src" -cf - etc opnsense | \
    ssh $SSH_OPTS "$HOST" "tar --no-same-owner --no-same-permissions -C /usr/local -xf -"

echo "==> Installing binaries..."
ssh $SSH_OPTS "$HOST" "mkdir -p /usr/local/bin /usr/local/share/cliproxyapi /usr/local/share/examples/cliproxyapi /usr/local/share/doc/cliproxyapi"
scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/cliproxyapi-freebsd-amd64" "$HOST:/usr/local/bin/cliproxyapi"
scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/cliproxyapi-plus-freebsd-amd64" "$HOST:/usr/local/bin/cliproxyapi-plus"
scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/cliproxy-rs-freebsd-amd64" "$HOST:/usr/local/bin/cliproxy-rs"
if [ -f "$REPO_ROOT/dist/cliproxyapi-config.example.yaml" ]; then
    scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/cliproxyapi-config.example.yaml" "$HOST:/usr/local/share/examples/cliproxyapi/config.example.yaml"
fi
if [ -f "$REPO_ROOT/dist/upstream-versions.env" ]; then
    . "$REPO_ROOT/dist/upstream-versions.env"
fi
if [ -f "$REPO_ROOT/dist/cliproxy-rs-version.txt" ]; then
    RS_TAG="$(tr -d ' \t\r\n' < "$REPO_ROOT/dist/cliproxy-rs-version.txt" 2>/dev/null || echo unknown)"
    RS_VER="${RS_TAG#v}"
    printf '{"main":"%s","plus":"%s","rs":"%s","main_tag":"%s","plus_tag":"%s","rs_tag":"%s"}\n' \
        "${CLIPROXYAPI_VERSION:-unknown}" "${CLIPROXYAPIPLUS_VERSION:-unknown}" "$RS_VER" \
        "${CLIPROXYAPI_TAG:-unknown}" "${CLIPROXYAPIPLUS_TAG:-unknown}" "$RS_TAG" > "$REPO_ROOT/dist/upstream-versions.json" 2>/dev/null || true
fi
if [ -f "$REPO_ROOT/dist/upstream-versions.json" ]; then
    scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/upstream-versions.json" "$HOST:/usr/local/share/cliproxyapi/upstream-versions.json"
fi
if [ -f "$REPO_ROOT/dist/LICENSE-CLIProxyAPI" ]; then
    scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/LICENSE-CLIProxyAPI" "$HOST:/usr/local/share/doc/cliproxyapi/LICENSE-CLIProxyAPI"
fi
if [ -f "$REPO_ROOT/dist/LICENSE-CLIProxyAPIPlus" ]; then
    scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/LICENSE-CLIProxyAPIPlus" "$HOST:/usr/local/share/doc/cliproxyapi/LICENSE-CLIProxyAPIPlus"
fi
if [ -f "$REPO_ROOT/dist/LICENSE-cliproxy-rs" ]; then
    scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/LICENSE-cliproxy-rs" "$HOST:/usr/local/share/doc/cliproxyapi/LICENSE-cliproxy-rs"
fi
if [ -f "$REPO_ROOT/dist/NOTICE-cliproxy-rs" ]; then
    scp -o ControlPath="$CTL_SOCK" "$REPO_ROOT/dist/NOTICE-cliproxy-rs" "$HOST:/usr/local/share/doc/cliproxyapi/NOTICE-cliproxy-rs"
fi

echo "==> Setting permissions and registering plugin..."
ssh $SSH_OPTS "$HOST" /bin/sh <<'EOF'
chmod 0755 \
    /usr/local/bin/cliproxyapi \
    /usr/local/bin/cliproxyapi-plus \
    /usr/local/bin/cliproxy-rs \
    /usr/local/etc/rc.d/cliproxyapi \
    /usr/local/etc/rc.syshook.d/start/90-cliproxyapi \
    /usr/local/opnsense/scripts/OPNsense/CliProxyApi/*
mkdir -p /var/db/cliproxyapi/auths /usr/local/etc/cliproxyapi /var/log/cliproxyapi
chmod 0700 /var/db/cliproxyapi /var/db/cliproxyapi/auths /var/log/cliproxyapi 2>/dev/null || true
if [ -f /usr/local/etc/rc.d/configd ]; then
    /usr/local/etc/rc.d/configd restart
fi
if [ -f /usr/local/opnsense/mvc/script/run_migrations.php ]; then
    /usr/local/opnsense/mvc/script/run_migrations.php OPNsense/CliProxyApi
fi
if [ -x /usr/local/sbin/configctl ]; then
    /usr/local/sbin/configctl template reload OPNsense/CliProxyApi >/dev/null 2>&1 || true
    /usr/local/sbin/configctl template reload OPNsense/Syslog >/dev/null 2>&1 || true
    /usr/local/sbin/configctl syslog reload >/dev/null 2>&1 || true
fi
if [ -f /usr/local/etc/rc.configure_plugins ]; then
    /usr/local/etc/rc.configure_plugins POST_INSTALL
fi
EOF

echo "==> Done! Open OPNsense GUI -> Services -> CLIProxyAPI"
