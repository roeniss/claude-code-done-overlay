#!/bin/bash
# Builds the host binary into bin/<asset> via cargo (dev / fallback use).
# Release artifacts for all platforms are produced by CI; this only builds
# for the machine it runs on.
set -e
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

case "$(uname -s)" in
  Darwin) ASSET="claude-code-done-overlay-macos-universal" ;;
  Linux)
    case "$(uname -m)" in
      x86_64)        ASSET="claude-code-done-overlay-linux-x86_64" ;;
      aarch64|arm64) ASSET="claude-code-done-overlay-linux-aarch64" ;;
      *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;;
    esac ;;
  *) echo "unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac

cd "$PLUGIN_ROOT"
cargo build --release
mkdir -p bin
cp target/release/claude-code-done-overlay "bin/$ASSET"
chmod +x "bin/$ASSET"
echo "[claude-code-done-overlay] Built bin/$ASSET"
