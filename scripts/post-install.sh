#!/bin/bash
# Best-effort: pre-build the binary if a Rust toolchain is present.
# Otherwise the binary is downloaded from GitHub Releases on first trigger.
set -e
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if command -v cargo >/dev/null 2>&1; then
  echo "[claude-code-done-overlay] Rust toolchain found — building from source..."
  bash "$PLUGIN_ROOT/scripts/build.sh" || true
else
  echo "[claude-code-done-overlay] No Rust toolchain; the binary will be downloaded from GitHub Releases on first use."
fi
