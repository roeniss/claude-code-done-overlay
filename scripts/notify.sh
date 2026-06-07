#!/bin/bash
# Launches the overlay binary, fetching it on first use.
#
# Resolution order for the binary:
#   1. cached at bin/<asset>
#   2. downloaded from GitHub Releases (verified against SHA256SUMS)
#   3. built from source with cargo (fallback)
#
# Unsupported environments (headless Linux, Windows, other) exit quietly.
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REPO="roeniss/claude-code-done-overlay"

# --- GUI guard: no display on Linux => unsupported, do nothing ---
if [ "$(uname -s)" = "Linux" ] && [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ]; then
  exit 0
fi

# --- OS/arch -> release asset name ---
case "$(uname -s)" in
  Darwin) ASSET="claude-code-done-overlay-macos-universal" ;;
  Linux)
    case "$(uname -m)" in
      x86_64)        ASSET="claude-code-done-overlay-linux-x86_64" ;;
      aarch64|arm64) ASSET="claude-code-done-overlay-linux-aarch64" ;;
      *) exit 0 ;;
    esac ;;
  *) exit 0 ;;  # Windows / unsupported
esac

BIN="$PLUGIN_ROOT/bin/$ASSET"

plugin_version() {
  grep -m1 '"version"' "$PLUGIN_ROOT/.claude-plugin/plugin.json" \
    | sed -E 's/.*"version"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/'
}

sha256_of() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    sha256sum "$1" | awk '{print $1}'
  fi
}

# Download the asset and verify it against the release SHA256SUMS.
# Refuses to install an unverified binary.
download() {
  local ver url tmp sums expected actual
  ver="$(plugin_version)"
  [ -n "$ver" ] || return 1
  command -v curl >/dev/null 2>&1 || return 1
  url="https://github.com/$REPO/releases/download/v$ver"

  sums="$(curl -fsSL "$url/SHA256SUMS" 2>/dev/null)" || return 1
  expected="$(printf '%s\n' "$sums" | awk -v a="$ASSET" '$2==a || $2=="*"a {print $1}' | head -1)"
  [ -n "$expected" ] || return 1

  mkdir -p "$PLUGIN_ROOT/bin"
  tmp="$BIN.tmp.$$"
  curl -fsSL "$url/$ASSET" -o "$tmp" || { rm -f "$tmp"; return 1; }
  actual="$(sha256_of "$tmp")"
  if [ "$expected" != "$actual" ]; then
    rm -f "$tmp"
    return 1
  fi
  chmod +x "$tmp" && mv "$tmp" "$BIN"
}

build_from_source() {
  command -v cargo >/dev/null 2>&1 || return 1
  ( cd "$PLUGIN_ROOT" && cargo build --release ) >/dev/null 2>&1 || return 1
  mkdir -p "$PLUGIN_ROOT/bin"
  cp "$PLUGIN_ROOT/target/release/claude-code-done-overlay" "$BIN" && chmod +x "$BIN"
}

if [ ! -x "$BIN" ]; then
  download || build_from_source
fi

if [ -x "$BIN" ]; then
  nohup "$BIN" -m "Claude Code: Ready for input" >/dev/null 2>&1 &
  disown 2>/dev/null || true
fi
exit 0
