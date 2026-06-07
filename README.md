# ClaudeCodeDoneOverlay

**[English](README.md)** | [한국어](README.ko.md) | [中文](README.zh.md)

![demo](demo.png)

A macOS app that displays a fullscreen overlay notification and plays a sound when Claude Code finishes responding and waits for your input.

Like [MeetingBar](https://github.com/leits/MeetingBar)'s meeting alerts, it takes over the screen so you never miss when Claude is ready — even if you're in another app.

## Install

```bash
claude plugin marketplace add https://github.com/roeniss/claude-code-done-overlay.git
claude plugin install claude-code-done-overlay
```

No manual configuration needed — hooks are registered automatically. An Apple Silicon binary ships pre-built, so it runs immediately; if it is ever missing it is rebuilt automatically on the first trigger. Just restart Claude Code and start a conversation.

**Triggers:**
- Claude finishes responding and waits for your next prompt (Stop)
- Claude presents a multiple-choice question (AskUserQuestion)

## CLI Options

```
ClaudeCodeDoneOverlay [options]
  -m, --message <text>    Message to display (default: "응답 완료 — 입력 대기 중")
  -t, --timeout <sec>     Auto-dismiss after N seconds (omit to stay until dismissed)
  -h, --help              Show help
```

## Test

After install, just start a new Claude Code session and send any message. When Claude finishes responding, the fullscreen overlay should appear.

To test the binary directly:

```bash
bash ~/.claude/plugins/cache/claude-code-done-overlay/claude-code-done-overlay/*/scripts/notify.sh
```

Expected behavior:
1. Entire screen covered with a semi-transparent black overlay
2. "Claude Code" title + message displayed in the center
3. macOS alert sound plays once
4. Dismissed immediately by any key press or click (or auto-dismissed after timeout)

Duplicate prevention: if an overlay is already showing, a new invocation kills the existing one and shows a fresh overlay.

## Update

```bash
claude plugin marketplace update claude-code-done-overlay
claude plugin update claude-code-done-overlay
```

Restart Claude Code to apply.

## Uninstall

```bash
claude plugin uninstall claude-code-done-overlay
claude plugin marketplace remove claude-code-done-overlay
```

## Requirements

- macOS 13+ (Apple Silicon)
- Swift 5.9+ (only needed if the pre-built binary has to be rebuilt)
