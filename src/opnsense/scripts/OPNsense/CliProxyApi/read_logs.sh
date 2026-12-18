#!/bin/sh
# Read bounded service/oauth/file logs for the diagnostics page.
set -u

TARGET="${1:-service}"
LINES="${2:-120}"
case "$LINES" in
    ''|*[!0-9]*) LINES=120 ;;
esac
if [ "$LINES" -lt 1 ]; then
    LINES=1
elif [ "$LINES" -gt 500 ]; then
    LINES=500
fi

case "$TARGET" in
    oauth)
        LOG=/var/log/cliproxyapi/oauth-login.log
        if [ -f "$LOG" ]; then
            tail -n "$LINES" "$LOG"
        else
            echo "No OAuth login log yet ($LOG)."
        fi
        ;;
    file)
        latest=$(ls -t /var/db/cliproxyapi/logs/*.log 2>/dev/null | head -n 1 || true)
        if [ -n "$latest" ] && [ -f "$latest" ]; then
            tail -n "$LINES" "$latest"
        else
            echo "No rotating CLIProxyAPI log files yet (/var/db/cliproxyapi/logs/*.log)."
        fi
        ;;
    service|*)
        latest=""
        for f in /var/log/cliproxyapi/cliproxyapi_*.log; do
            [ -f "$f" ] || continue
            if [ -z "$latest" ] || [ "$f" -nt "$latest" ]; then
                latest="$f"
            fi
        done
        if [ -n "$latest" ] && [ -f "$latest" ]; then
            tail -n "$LINES" "$latest"
        elif [ -f /var/log/system/latest.log ]; then
            grep -i cliproxyapi /var/log/system/latest.log | tail -n "$LINES" || true
        else
            echo "No CLIProxyAPI syslog found yet (/var/log/cliproxyapi/cliproxyapi_*.log or /var/log/system/latest.log)."
        fi
        ;;
esac
