#!/bin/sh
# Emit JSON stats for the GUI and dashboard widget.
set -u

. /etc/rc.conf.d/cliproxyapi 2>/dev/null || true
BIN="${cliproxyapi_binary:-/usr/local/bin/cliproxyapi}"
CONF="${cliproxyapi_config:-/usr/local/etc/cliproxyapi/config.yaml}"
VARIANT="${cliproxyapi_variant:-main}"
AUTH_DIR="${cliproxyapi_auth_dir:-/var/db/cliproxyapi/auths}"

PIDFILE=/var/run/cliproxyapi.pid
RUNNING=false
PID=""
if [ -f "$PIDFILE" ]; then
    PID=$(cat "$PIDFILE" 2>/dev/null || true)
    if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
        RUNNING=true
    else
        PID=""
    fi
fi

AUTH_COUNT=0
if [ -d "$AUTH_DIR" ]; then
    AUTH_COUNT=$(find "$AUTH_DIR" -maxdepth 1 -type f -name '*.json' 2>/dev/null | wc -l | tr -d ' \t\n')
    [ -n "$AUTH_COUNT" ] || AUTH_COUNT=0
fi

VERSIONS='{}'
if [ -f /usr/local/share/cliproxyapi/upstream-versions.json ]; then
    VERSIONS=$(tr -d '\r\n' < /usr/local/share/cliproxyapi/upstream-versions.json 2>/dev/null || printf '{}')
    [ -n "$VERSIONS" ] || VERSIONS='{}'
fi

json_escape() {
    printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

printf '{"ok":true,"running":%s,"pid":"%s","variant":"%s","binary":"%s","config_path":"%s","auth_dir":"%s","auth_files":%s,"versions":%s}\n' \
    "$RUNNING" \
    "$(json_escape "$PID")" \
    "$(json_escape "$VARIANT")" \
    "$(json_escape "$BIN")" \
    "$(json_escape "$CONF")" \
    "$(json_escape "$AUTH_DIR")" \
    "$AUTH_COUNT" \
    "$VERSIONS"
