# ClaudeCodeDoneOverlay

[English](README.md) | [한국어](README.ko.md) | **[中文](README.zh.md)**

![demo](demo.png)

当 Claude Code 完成响应并等待输入时，显示全屏覆盖通知并播放提示音的 macOS 与 Linux 应用。

类似 [MeetingBar](https://github.com/leits/MeetingBar) 的会议提醒，即使你在使用其他应用，也不会错过 Claude 准备就绪的时刻。

## 安装

```bash
claude plugin marketplace add https://github.com/roeniss/claude-code-done-overlay.git
claude plugin install claude-code-done-overlay
```

无需手动配置 — hook 自动注册。首次触发时，会从 GitHub Releases 下载与操作系统/架构匹配的预构建二进制文件，并用发布的 `SHA256SUMS` 校验；若无法下载且存在 Rust 工具链，则从源码构建。重启 Claude Code 后开始对话即可。

**触发条件：**
- Claude 完成响应并等待下一条输入时（Stop）
- Claude 展示选择题并等待回答时（AskUserQuestion）

## CLI 选项

```
claude-code-done-overlay [options]
  -m, --message <text>    显示的消息 (默认: "Ready for input")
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
3. 播放一次短提示音
4. 按任意键或点击立即关闭（或超时后自动关闭）

防重复运行：如果覆盖层已经显示，新的调用不做任何操作，现有覆盖层保持不变。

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

## 平台支持

| 平台 | 状态 |
| --- | --- |
| macOS 13+ (Apple Silicon 与 Intel) | ✅ 支持 (通用二进制) |
| Linux + X11 (x86_64 / aarch64) | ✅ 支持 |
| Linux + Wayland | ⚠️ 尽力支持 (置顶/输入捕获可能不稳定) |
| 无显示器 / SSH、WSL、Windows | ❌ 不支持 — hook 静默退出 |

全屏覆盖层需要桌面 GUI 会话，因此无显示器环境刻意不在范围内。

## 系统要求

- 受支持平台上的桌面 GUI 会话（见上表）。
- 从源码构建（仅在无法下载发布版时作为回退）：[Rust](https://rustup.rs) 工具链。Linux 还需安装 GUI/音频开发库，例如 Debian/Ubuntu：
  ```bash
  sudo apt-get install -y libasound2-dev libudev-dev libxkbcommon-dev \
    libwayland-dev libgl1-mesa-dev libxcb1-dev libx11-dev
  ```
