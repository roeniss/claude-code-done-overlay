#!/bin/bash
# Builds the Apple Silicon (arm64) binary into bin/ClaudeCodeDoneOverlay.
# Works with Command Line Tools only — no full Xcode required.
set -e
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$PLUGIN_ROOT/bin"
swiftc -O -target arm64-apple-macosx13.0 \
  "$PLUGIN_ROOT/Sources/main.swift" \
  -o "$PLUGIN_ROOT/bin/ClaudeCodeDoneOverlay"
chmod +x "$PLUGIN_ROOT/bin/ClaudeCodeDoneOverlay"
echo "[claude-code-done-overlay] Built binary:"
lipo -info "$PLUGIN_ROOT/bin/ClaudeCodeDoneOverlay"
