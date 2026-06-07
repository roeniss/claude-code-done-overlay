# ClaudeCodeDoneOverlay

[English](README.md) | [한국어](README.ko.md) | **[中文](README.zh.md)**

![demo](demo.png)

当 Claude Code 完成响应并等待输入时，显示全屏覆盖通知并播放提示音的 macOS 应用。

类似 [MeetingBar](https://github.com/leits/MeetingBar) 的会议提醒，即使你在使用其他应用，也不会错过 Claude 准备就绪的时刻。

## 安装

```bash
claude plugin marketplace add https://github.com/roeniss/claude-code-done-overlay.git
claude plugin install claude-code-done-overlay
```

无需手动配置 — hook 自动注册。已内置预构建的 Apple Silicon 二进制文件，可直接运行；若缺失则在首次触发时自动构建。重启 Claude Code 后开始对话即可。

**触发条件：**
- Claude 完成响应并等待下一条输入时（Stop）
- Claude 展示选择题并等待回答时（AskUserQuestion）

## CLI 选项

```
ClaudeCodeDoneOverlay [options]
  -m, --message <text>    显示的消息 (默认: "응답 완료 — 입력 대기 중")
  -t, --timeout <sec>     N秒后自动关闭 (省略则保持到手动关闭)
  -h, --help              显示帮助
```

## 测试

安装后，打开新的 Claude Code 会话并发送任何消息。当 Claude 完成响应时，全屏覆盖层应该出现。

直接测试二进制文件：

```bash
bash ~/.claude/plugins/cache/claude-code-done-overlay/claude-code-done-overlay/*/scripts/notify.sh
```

正常行为：
1. 整个屏幕被半透明黑色覆盖
2. 屏幕中央显示 "Claude Code" 标题 + 消息
3. macOS 提示音播放一次
4. 按任意键或点击立即关闭（或超时后自动关闭）

防重复运行：如果覆盖层已经显示，新的调用会终止现有实例并显示新的覆盖层。

## 更新

```bash
claude plugin marketplace update claude-code-done-overlay
claude plugin update claude-code-done-overlay
```

重启 Claude Code 以应用更新。

## 卸载

```bash
claude plugin uninstall claude-code-done-overlay
claude plugin marketplace remove claude-code-done-overlay
```

## 系统要求

- macOS 13+ (Apple Silicon)
- Swift 5.9+ (仅在需要重新构建预构建二进制文件时需要)
