# ClaudeCodeDoneOverlay

[English](README.md) | **[한국어](README.ko.md)** | [中文](README.zh.md)

![demo](demo.png)

Claude Code가 응답을 완료하고 입력을 기다릴 때, 화면 전체를 덮는 풀스크린 오버레이 알림과 사운드를 재생하는 macOS 앱.

[MeetingBar](https://github.com/leits/MeetingBar)의 미팅 알림처럼, 다른 작업 중이어도 놓치지 않도록 화면을 점유한다.

## 설치

```bash
claude plugin marketplace add https://github.com/roeniss/claude-code-done-overlay.git
claude plugin install claude-code-done-overlay
```

수동 설정 불필요 — hook이 자동 등록된다. Apple Silicon 바이너리가 사전 빌드되어 포함돼 바로 실행되며, 없을 경우 최초 트리거 시 자동 빌드된다. Claude Code 재시작 후 대화를 시작하면 된다.

**발동 조건:**
- Claude가 응답을 끝내고 다음 입력을 기다릴 때 (Stop)
- Claude가 선택지를 제시하고 답변을 기다릴 때 (AskUserQuestion)

## CLI 옵션

```
ClaudeCodeDoneOverlay [options]
  -m, --message <text>    표시할 메시지 (default: "응답 완료 — 입력 대기 중")
  -t, --timeout <sec>     N초 후 자동 닫힘 (생략 시 닫을 때까지 유지)
  -h, --help              도움말
```

## 동작 테스트

설치 후 새 Claude Code 세션을 열고 아무 메시지나 보내면 된다. Claude가 응답을 끝내면 풀스크린 오버레이가 뜬다.

바이너리를 직접 테스트하려면:

```bash
bash ~/.claude/plugins/cache/claude-code-done-overlay/claude-code-done-overlay/*/scripts/notify.sh
```

정상 동작 시:
1. 화면 전체가 반투명 검은색으로 덮임
2. 중앙에 "Claude Code" 제목 + 메시지 표시
3. macOS 알림음이 한 번 재생됨
4. 아무 키 또는 클릭으로 즉시 닫힘 (또는 timeout 후 자동 닫힘)

중복 실행 방지: 이미 오버레이가 떠 있을 때 다시 호출하면, 기존 인스턴스를 종료하고 새로 띄운다.

## 업데이트

```bash
claude plugin marketplace update claude-code-done-overlay
claude plugin update claude-code-done-overlay
```

적용하려면 Claude Code를 재시작한다.

## 삭제

```bash
claude plugin uninstall claude-code-done-overlay
claude plugin marketplace remove claude-code-done-overlay
```

## 요구사항

- macOS 13+ (Apple Silicon)
- Swift 5.9+ (사전 빌드 바이너리를 재빌드해야 할 때만 필요)
