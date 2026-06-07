#!/bin/bash
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BIN="$PLUGIN_ROOT/bin/ClaudeCodeDoneOverlay"

if [ ! -x "$BIN" ]; then
  bash "$PLUGIN_ROOT/scripts/build.sh" >/dev/null 2>&1
fi

if [ -x "$BIN" ]; then
  nohup "$BIN" -m "Claude Code: Ready for input" >/dev/null 2>&1 &
  disown
fi
exit 0
