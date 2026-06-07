# ClaudeCodeDoneOverlay

[English](README.md) | **[한국어](README.ko.md)**

![demo](demo.png)

Claude Code가 응답을 완료하고 입력을 기다릴 때, 화면 전체를 덮는 풀스크린 오버레이 알림과 사운드를 재생하는 macOS·Linux 앱.

[MeetingBar](https://github.com/leits/MeetingBar)의 미팅 알림처럼, 다른 작업 중이어도 놓치지 않도록 화면을 점유한다.

## 설치

```bash
claude plugin marketplace add https://github.com/roeniss/claude-code-done-overlay.git
claude plugin install claude-code-done-overlay
```

수동 설정 불필요 — hook이 자동 등록된다. 최초 트리거 시 OS/아키텍처에 맞는 사전 빌드 바이너리를 GitHub Releases에서 받아 릴리스의 `SHA256SUMS`로 검증한다. 다운로드가 불가능하고 Rust 툴체인이 있으면 소스에서 빌드한다. Claude Code 재시작 후 대화를 시작하면 된다.

**발동 조건:**
- Claude가 응답을 끝내고 다음 입력을 기다릴 때 (Stop)
- Claude가 선택지를 제시하고 답변을 기다릴 때 (AskUserQuestion)

## CLI 옵션

```
claude-code-done-overlay [options]
  -m, --message <text>    표시할 메시지 (default: "Ready for input")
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
3. 짧은 차임음이 한 번 재생됨
4. 아무 키 또는 클릭으로 즉시 닫힘 (또는 timeout 후 자동 닫힘)

중복 실행 방지: 이미 오버레이가 떠 있을 때 다시 호출하면, 새 호출은 아무 동작도 하지 않고 기존 오버레이가 그대로 유지된다.

## 업데이트

```bash
claude plugin marketplace update roeniss
claude plugin update claude-code-done-overlay@roeniss
```

적용하려면 Claude Code를 재시작한다. (`claude plugin update`는 `<plugin>@<marketplace>`
형식이 필요하다 — bare 이름은 해석되지 않는다.)

## 삭제

```bash
claude plugin uninstall claude-code-done-overlay
claude plugin marketplace remove roeniss
```

## 지원 플랫폼

| 플랫폼 | 상태 |
| --- | --- |
| macOS 13+ (Apple Silicon & Intel) | ✅ 지원 (universal 바이너리) |
| Linux + X11 (x86_64 / aarch64) | ✅ 지원 |
| Linux + Wayland | ⚠️ best-effort (always-on-top·입력 그랩 불안정 가능) |
| headless / SSH (디스플레이 없음), WSL, Windows | ❌ 미지원 — hook이 조용히 종료 |

풀스크린 오버레이는 데스크톱 GUI 세션이 필요하므로 디스플레이 없는 환경은 의도적으로 범위 밖이다.

## 요구사항

- 지원 플랫폼의 데스크톱 GUI 세션 (위 표 참고).
- 소스 빌드 (릴리스 다운로드가 불가능할 때 폴백으로만 사용): [Rust](https://rustup.rs) 툴체인. Linux는 GUI/오디오 dev 라이브러리도 필요, 예) Debian/Ubuntu:
  ```bash
  sudo apt-get install -y libasound2-dev libudev-dev libxkbcommon-dev \
    libwayland-dev libgl1-mesa-dev libxcb1-dev libx11-dev
  ```
