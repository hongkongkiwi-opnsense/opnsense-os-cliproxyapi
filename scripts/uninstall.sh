#!/bin/sh
# Cleanly uninstall os-cliproxyapi from OPNsense (for source/SSH installs).
# Usage: sh scripts/uninstall.sh [--purge]
set -eu

PURGE=0
if [ "${1:-}" = "--purge" ]; then
    PURGE=1
fi

echo "==> Stopping CLIProxyAPI..."
[ -x /usr/local/etc/rc.d/cliproxyapi ] && /usr/local/etc/rc.d/cliproxyapi stop </dev/null >/dev/null 2>&1 || true

echo "==> Removing plugin files..."
rm -f /etc/rc.conf.d/cliproxyapi /var/run/cliproxyapi.pid /var/run/cliproxyapi-oauth.pid
rm -f /usr/local/etc/rc.d/cliproxyapi
rm -f /usr/local/etc/rc.syshook.d/start/90-cliproxyapi
rm -f /usr/local/etc/inc/plugins.inc.d/cliproxyapi.inc
rm -f /usr/local/opnsense/version/cliproxyapi
rm -f /usr/local/opnsense/service/conf/actions.d/actions_cliproxyapi.conf
rm -rf /usr/local/opnsense/service/templates/OPNsense/CliProxyApi
rm -f /usr/local/opnsense/service/templates/OPNsense/Syslog/local/cliproxyapi.conf
rm -f /usr/local/opnsense/www/js/widgets/CliProxyApi.js
rm -f /usr/local/opnsense/www/js/widgets/Metadata/CliProxyApi.xml
rm -rf /usr/local/opnsense/mvc/app/models/OPNsense/CliProxyApi
rm -rf /usr/local/opnsense/mvc/app/controllers/OPNsense/CliProxyApi
rm -rf /usr/local/opnsense/mvc/app/views/OPNsense/CliProxyApi
rm -rf /usr/local/opnsense/mvc/app/library/OPNsense/CliProxyApi
rm -rf /usr/local/opnsense/scripts/OPNsense/CliProxyApi
rm -f /usr/local/bin/cliproxyapi /usr/local/bin/cliproxyapi-plus /usr/local/bin/cliproxy-rs
rm -rf /usr/local/share/cliproxyapi /usr/local/share/examples/cliproxyapi /usr/local/share/doc/cliproxyapi

if [ "$PURGE" -eq 1 ]; then
    echo "==> Purging config, auth credentials and logs..."
    rm -rf /usr/local/etc/cliproxyapi /var/db/cliproxyapi /var/log/cliproxyapi
fi

echo "==> Flushing OPNsense plugin & menu caches..."
[ -f /usr/local/etc/rc.d/configd ] && /usr/local/etc/rc.d/configd restart >/dev/null 2>&1 || true
[ -f /usr/local/etc/rc.configure_plugins ] && /usr/local/etc/rc.configure_plugins POST_DEINSTALL >/dev/null 2>&1 || true
echo "==> os-cliproxyapi uninstalled."
