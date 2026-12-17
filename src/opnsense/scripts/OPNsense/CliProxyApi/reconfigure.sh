#!/bin/sh
# Apply OPNsense template changes and restart/stop CLIProxyAPI as configured.
set -eu

CONFIGCTL=/usr/local/sbin/configctl
if [ ! -x "$CONFIGCTL" ]; then
    CONFIGCTL=$(command -v configctl 2>/dev/null || true)
fi
if [ -n "$CONFIGCTL" ]; then
    "$CONFIGCTL" template reload OPNsense/CliProxyApi >/dev/null 2>&1 || true
    "$CONFIGCTL" template reload OPNsense/Syslog >/dev/null 2>&1 || true
    "$CONFIGCTL" syslog reload >/dev/null 2>&1 || true
fi

mkdir -p /usr/local/etc/cliproxyapi /var/db/cliproxyapi /var/log/cliproxyapi

AUTH_DIR=""
if [ -f /etc/rc.conf.d/cliproxyapi ]; then
    AUTH_DIR=$(sed -n 's/^cliproxyapi_auth_dir="\(.*\)"$/\1/p' /etc/rc.conf.d/cliproxyapi 2>/dev/null | head -n 1 || true)
fi
[ -n "$AUTH_DIR" ] || AUTH_DIR=/var/db/cliproxyapi/auths
mkdir -p "$AUTH_DIR"

chmod 0700 /var/db/cliproxyapi "$AUTH_DIR" /var/log/cliproxyapi 2>/dev/null || true
for cfg in /usr/local/etc/cliproxyapi/config.yaml /usr/local/etc/cliproxyapi/config.custom.yaml; do
    if [ -f "$cfg" ]; then
        chmod 0600 "$cfg" 2>/dev/null || true
    fi
done

RC=/usr/local/etc/rc.d/cliproxyapi
if [ -x "$RC" ]; then
    if [ -f /etc/rc.conf.d/cliproxyapi ] && grep -q '^cliproxyapi_enable="YES"' /etc/rc.conf.d/cliproxyapi; then
        if "$RC" status >/dev/null 2>&1; then
            "$RC" restart >/dev/null 2>&1 || true
        else
            "$RC" start >/dev/null 2>&1 || true
        fi
    else
        "$RC" stop >/dev/null 2>&1 || true
    fi
fi

echo "CLIProxyAPI configuration applied."
