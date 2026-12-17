#!/bin/sh
# Download FreeBSD amd64 binaries for both CLIProxyAPI variants into dist/.
# Usage:
#   sh scripts/fetch-binaries.sh
#   CLIPROXYAPI_VERSION=8.1.31 CLIPROXYAPIPLUS_VERSION=8.1.20-0 sh scripts/fetch-binaries.sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST="$REPO_ROOT/dist"
mkdir -p "$DIST"

TMP="$(mktemp -d /tmp/cliproxyapi-fetch.XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

fetch_url() {
    url="$1"
    out="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$out"
    elif command -v fetch >/dev/null 2>&1; then
        fetch -q -o "$out" "$url"
    else
        echo "ERROR: curl or fetch is required" >&2
        exit 1
    fi
}

latest_tag() {
    repo="$1"
    if ! command -v curl >/dev/null 2>&1; then
        echo "ERROR: curl is required to resolve the latest release of $repo (or set CLIPROXYAPI_VERSION / CLIPROXYAPIPLUS_VERSION)" >&2
        exit 1
    fi
    url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest" 2>/dev/null || true)"
    tag="${url##*/}"
    case "$tag" in
        v*) printf '%s\n' "$tag" ;;
        *)
            echo "ERROR: could not resolve latest release tag for $repo (got '$tag')" >&2
            exit 1
            ;;
    esac
}

normalize_tag() {
    case "$1" in
        v*) printf '%s\n' "$1" ;;
        *) printf 'v%s\n' "$1" ;;
    esac
}

sha256_of() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    elif command -v sha256 >/dev/null 2>&1; then
        sha256 -q "$1"
    else
        echo "ERROR: no sha256 utility found (need sha256sum, shasum or sha256)" >&2
        return 1
    fi
}

verify_checksum() {
    tgz="$1"
    repo="$2"
    tag="$3"
    asset="$4"
    checks="$TMP/checksums-$(basename "$tgz").txt"
    if ! fetch_url "https://github.com/$repo/releases/download/$tag/checksums.txt" "$checks" 2>/dev/null; then
        echo "WARNING: checksums.txt not available for $repo $tag; skipping verification" >&2
        return 0
    fi
    expected="$(awk -v a="$asset" '$2 == a {print $1; exit}' "$checks" | tr -d '\r')"
    if [ -z "$expected" ]; then
        echo "WARNING: $asset not listed in checksums.txt for $repo $tag; skipping verification" >&2
        return 0
    fi
    actual="$(sha256_of "$tgz")"
    if [ "$expected" != "$actual" ]; then
        echo "ERROR: checksum mismatch for $asset ($repo $tag): expected $expected, got $actual" >&2
        return 1
    fi
    echo "    checksum OK: $asset"
}

download_variant() {
    repo="$1"
    tag="$2"
    candidates="$3"
    dest="$4"
    license_dest="$5"
    cfg_dest="$6"
    work="$TMP/$(basename "$dest")"
    mkdir -p "$work"
    asset=""
    tgz=""
    for candidate in $candidates; do
        if fetch_url "https://github.com/$repo/releases/download/$tag/$candidate" "$work/$candidate" 2>/dev/null; then
            asset="$candidate"
            tgz="$work/$candidate"
            break
        fi
        rm -f "$work/$candidate"
    done
    if [ -z "$asset" ] || [ ! -f "$tgz" ]; then
        echo "ERROR: no FreeBSD amd64 asset found for $repo $tag (tried: $candidates)" >&2
        exit 1
    fi
    echo "==> $repo $tag: $asset"
    verify_checksum "$tgz" "$repo" "$tag" "$asset"

    extract="$work/extract"
    mkdir -p "$extract"
    tar -xzf "$tgz" -C "$extract"
    bin="$(find "$extract" -maxdepth 2 -type f \( -name 'cli-proxy-api' -o -name 'cli-proxy-api-plus' \) | head -n 1)"
    if [ -z "$bin" ]; then
        echo "ERROR: expected cli-proxy-api binary inside $asset" >&2
        exit 1
    fi
    cp "$bin" "$dest"
    chmod 0755 "$dest"
    if [ -n "$license_dest" ] && [ -f "$extract/LICENSE" ]; then
        cp "$extract/LICENSE" "$license_dest"
    fi
    if [ -n "$cfg_dest" ] && [ -f "$extract/config.example.yaml" ]; then
        cp "$extract/config.example.yaml" "$cfg_dest"
    fi
}

MAIN_TAG="${CLIPROXYAPI_VERSION:-${CLIPROXYAPI_TAG:-}}"
if [ -n "$MAIN_TAG" ]; then
    MAIN_TAG="$(normalize_tag "$MAIN_TAG")"
else
    MAIN_TAG="$(latest_tag router-for-me/CLIProxyAPI)"
fi
PLUS_TAG="${CLIPROXYAPIPLUS_VERSION:-${CLIPROXYAPIPLUS_TAG:-}}"
if [ -n "$PLUS_TAG" ]; then
    PLUS_TAG="$(normalize_tag "$PLUS_TAG")"
else
    PLUS_TAG="$(latest_tag kaitranntt/CLIProxyAPIPlus)"
fi
MAIN_VER="${MAIN_TAG#v}"
PLUS_VER="${PLUS_TAG#v}"

echo "==> Fetching CLIProxyAPI $MAIN_TAG"
download_variant \
    "router-for-me/CLIProxyAPI" \
    "$MAIN_TAG" \
    "CLIProxyAPI_${MAIN_VER}_freebsd_amd64.tar.gz CLIProxyAPI_${MAIN_VER}_freebsd_amd64_no-plugin.tar.gz" \
    "$DIST/cliproxyapi-freebsd-amd64" \
    "$DIST/LICENSE-CLIProxyAPI" \
    "$DIST/cliproxyapi-config.example.yaml"

echo "==> Fetching CLIProxyAPIPlus $PLUS_TAG"
download_variant \
    "kaitranntt/CLIProxyAPIPlus" \
    "$PLUS_TAG" \
    "CLIProxyAPIPlus_${PLUS_VER}_freebsd_amd64_no-plugin.tar.gz CLIProxyAPIPlus_${PLUS_VER}_freebsd_amd64.tar.gz" \
    "$DIST/cliproxyapi-plus-freebsd-amd64" \
    "$DIST/LICENSE-CLIProxyAPIPlus" \
    ""

cat > "$DIST/upstream-versions.env" <<EOF
CLIPROXYAPI_TAG=$MAIN_TAG
CLIPROXYAPI_VERSION=$MAIN_VER
CLIPROXYAPIPLUS_TAG=$PLUS_TAG
CLIPROXYAPIPLUS_VERSION=$PLUS_VER
EOF

cat > "$DIST/upstream-versions.json" <<EOF
{"main":"$MAIN_VER","plus":"$PLUS_VER","main_tag":"$MAIN_TAG","plus_tag":"$PLUS_TAG"}
EOF

echo "==> Binaries staged in $DIST:"
ls -lh "$DIST/cliproxyapi-freebsd-amd64" "$DIST/cliproxyapi-plus-freebsd-amd64"
