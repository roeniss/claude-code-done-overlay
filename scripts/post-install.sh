#!/bin/bash
set -e
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
echo "[claude-code-done-overlay] Building ClaudeCodeDoneOverlay (Apple Silicon)..."
bash "$PLUGIN_ROOT/scripts/build.sh"
