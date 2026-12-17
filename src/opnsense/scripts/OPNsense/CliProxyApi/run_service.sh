#!/bin/sh
# Runs the selected CLIProxyAPI variant as the daemon child process.
set -eu

. /etc/rc.conf.d/cliproxyapi 2>/dev/null || true
: "${cliproxyapi_binary:=/usr/local/bin/cliproxyapi}"
: "${cliproxyapi_config:=/usr/local/etc/cliproxyapi/config.yaml}"
: "${cliproxyapi_auth_dir:=/var/db/cliproxyapi/auths}"

mkdir -p /var/db/cliproxyapi "$cliproxyapi_auth_dir" /var/log/cliproxyapi
chmod 0700 /var/db/cliproxyapi "$cliproxyapi_auth_dir" /var/log/cliproxyapi 2>/dev/null || true

cd /var/db/cliproxyapi
exec "$cliproxyapi_binary" --config "$cliproxyapi_config"
