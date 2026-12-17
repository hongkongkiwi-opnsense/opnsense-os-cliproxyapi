#!/bin/sh
# Launch a CLIProxyAPI provider OAuth login flow in the background.
# Output (login URL / device code) is written to /var/log/cliproxyapi/oauth-login.log.
set -u

PROVIDER="${1:-}"
if [ -z "$PROVIDER" ]; then
    echo "Usage: oauth_login.sh <provider>"
    exit 2
fi

. /etc/rc.conf.d/cliproxyapi 2>/dev/null || true
: "${cliproxyapi_binary:=/usr/local/bin/cliproxyapi}"
: "${cliproxyapi_config:=/usr/local/etc/cliproxyapi/config.yaml}"
: "${cliproxyapi_variant:=main}"

FLAG=""
case "$PROVIDER" in
    claude) FLAG="--claude-login" ;;
    codex) FLAG="--codex-login" ;;
    codex-device) FLAG="--codex-device-login" ;;
    antigravity) FLAG="--antigravity-login" ;;
    kimi) FLAG="--kimi-login" ;;
    kimi-ai) FLAG="--kimi-ai-login" ;;
    xai) FLAG="--xai-login" ;;
    devin) FLAG="--devin-login" ;;
    meta) FLAG="--meta-login" ;;
    copilot)
        if [ "$cliproxyapi_variant" = "rs" ]; then
            echo "ERROR: provider '$PROVIDER' is not supported by the cliproxy-rs variant."
            exit 2
        fi
        FLAG="--copilot-login"
        ;;
    google-ultra)
        if [ "$cliproxyapi_variant" = "rs" ]; then
            echo "ERROR: provider '$PROVIDER' is not supported by the cliproxy-rs variant."
            exit 2
        fi
        FLAG="--google-ultra-login"
        ;;
    *)
        if [ "$cliproxyapi_variant" != "plus" ]; then
            echo "ERROR: provider '$PROVIDER' requires the CLIProxyAPIPlus variant."
            exit 2
        fi
        case "$PROVIDER" in
            google) FLAG="--login" ;;
            kilo) FLAG="--kilo-login" ;;
            iflow) FLAG="--iflow-login" ;;
            iflow-cookie) FLAG="--iflow-cookie" ;;
            gitlab) FLAG="--gitlab-login" ;;
            gitlab-token) FLAG="--gitlab-token-login" ;;
            cursor) FLAG="--cursor-login" ;;
            kiro) FLAG="--kiro-login" ;;
            kiro-google) FLAG="--kiro-google-login" ;;
            kiro-aws) FLAG="--kiro-aws-login" ;;
            kiro-aws-authcode) FLAG="--kiro-aws-authcode" ;;
            github-copilot) FLAG="--github-copilot-login" ;;
            codebuddy) FLAG="--codebuddy-login" ;;
            qoder) FLAG="--qoder-login" ;;
            *)
                echo "ERROR: unknown provider '$PROVIDER'."
                exit 2
                ;;
        esac
        ;;
esac

if [ ! -x "$cliproxyapi_binary" ]; then
    echo "ERROR: CLIProxyAPI binary not found: $cliproxyapi_binary"
    exit 1
fi
if [ ! -f "$cliproxyapi_config" ]; then
    echo "ERROR: CLIProxyAPI config not found: $cliproxyapi_config"
    exit 1
fi

mkdir -p /var/log/cliproxyapi /var/db/cliproxyapi
chmod 0700 /var/log/cliproxyapi 2>/dev/null || true

LOG=/var/log/cliproxyapi/oauth-login.log
PIDFILE=/var/run/cliproxyapi-oauth.pid

if [ -f "$PIDFILE" ]; then
    OLD=$(cat "$PIDFILE" 2>/dev/null || true)
    if [ -n "$OLD" ] && kill -0 "$OLD" 2>/dev/null; then
        kill -TERM "$OLD" 2>/dev/null || true
    fi
    rm -f "$PIDFILE"
fi

: > "$LOG"
(
    cd /var/db/cliproxyapi
    exec "$cliproxyapi_binary" --config "$cliproxyapi_config" "$FLAG" --no-browser </dev/null >>"$LOG" 2>&1
) &
PID=$!
echo "$PID" > "$PIDFILE"
sleep 1

printf 'Started OAuth login for %s (%s, variant %s), pid %s.\nLog: %s\n\n' \
    "$PROVIDER" "$FLAG" "$cliproxyapi_variant" "$PID" "$LOG"
tail -n 40 "$LOG" 2>/dev/null || true
