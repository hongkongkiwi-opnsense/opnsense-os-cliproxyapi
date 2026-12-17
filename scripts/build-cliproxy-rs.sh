#!/bin/sh
# Build cliproxy-rs (Rust rewrite, vayungodara/cliproxy-rs) for FreeBSD amd64.
# Upstream publishes no FreeBSD release asset, so this compiles from source.
# Requires: rust/cargo, cmake, clang/libclang (bindgen), perl, curl, tar, make.
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST="$REPO_ROOT/dist"
mkdir -p "$DIST"

TMP="$(mktemp -d /tmp/cliproxy-rs-build.XXXXXX)"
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
    if ! command -v curl >/dev/null 2>&1; then
        echo "ERROR: curl is required to resolve the latest cliproxy-rs release (or set CLIPROXY_RS_VERSION)" >&2
        exit 1
    fi
    url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/vayungodara/cliproxy-rs/releases/latest" 2>/dev/null || true)"
    tag="${url##*/}"
    case "$tag" in
        v*) printf '%s\n' "$tag" ;;
        *)
            echo "ERROR: could not resolve latest cliproxy-rs release tag (got '$tag')" >&2
            exit 1
            ;;
    esac
}

TAG="${CLIPROXY_RS_VERSION:-${CLIPROXY_RS_TAG:-}}"
if [ -n "$TAG" ]; then
    case "$TAG" in
        v*) ;;
        *) TAG="v$TAG" ;;
    esac
else
    TAG="$(latest_tag)"
fi
VER="${TAG#v}"

if ! command -v cargo >/dev/null 2>&1; then
    echo "ERROR: cargo is required to build cliproxy-rs (install Rust >= 1.88)" >&2
    exit 1
fi

echo "==> Fetching cliproxy-rs $TAG source"
fetch_url "https://github.com/vayungodara/cliproxy-rs/archive/refs/tags/${TAG}.tar.gz" "$TMP/src.tar.gz"
mkdir -p "$TMP/src"
tar -xzf "$TMP/src.tar.gz" -C "$TMP/src"
SRC_DIR="$(find "$TMP/src" -maxdepth 1 -mindepth 1 -type d | head -n 1)"
if [ -z "$SRC_DIR" ] || [ ! -f "$SRC_DIR/Cargo.toml" ]; then
    echo "ERROR: could not extract cliproxy-rs source archive" >&2
    exit 1
fi

if [ -z "${LIBCLANG_PATH:-}" ]; then
    LIBCLANG="$(find /usr/local /usr/lib -maxdepth 5 \( -name 'libclang.so' -o -name 'libclang.so.*' -o -name 'libclang.dylib' \) 2>/dev/null | head -n 1 || true)"
    if [ -n "$LIBCLANG" ]; then
        export LIBCLANG_PATH="$(dirname "$LIBCLANG")"
        echo "==> Using LIBCLANG_PATH=$LIBCLANG_PATH"
    fi
fi

echo "==> Building cliproxy-rs $TAG for $(uname -s) $(uname -m)"
(
    cd "$SRC_DIR"
    export CARGO_TERM_COLOR=never
    export CPA_COMMIT="${TAG}"
    export CPA_BUILD_DATE="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    cargo build --release --locked -p cliproxy
)

BIN="$SRC_DIR/target/release/cliproxy"
if [ ! -f "$BIN" ]; then
    echo "ERROR: cargo build did not produce target/release/cliproxy" >&2
    exit 1
fi

install -m 0755 "$BIN" "$DIST/cliproxy-rs-freebsd-amd64"
if [ -f "$SRC_DIR/LICENSE" ]; then
    cp "$SRC_DIR/LICENSE" "$DIST/LICENSE-cliproxy-rs"
fi
if [ -f "$SRC_DIR/NOTICE" ]; then
    cp "$SRC_DIR/NOTICE" "$DIST/NOTICE-cliproxy-rs"
fi
printf '%s\n' "$TAG" > "$DIST/cliproxy-rs-version.txt"

echo "==> cliproxy-rs $TAG built:"
ls -lh "$DIST/cliproxy-rs-freebsd-amd64"
