import AppKit
import Foundation

let lockPath = "/tmp/ClaudeCodeDoneOverlay.lock"
let soundPath = "/System/Library/Sounds/ping.aiff"

func acquireLock() -> Bool {
    let fd = open(lockPath, O_CREAT | O_WRONLY | O_TRUNC, 0o644)
    guard fd >= 0 else { return false }
    var lock = flock()
    lock.l_type = Int16(F_WRLCK)
    lock.l_whence = Int16(SEEK_SET)
    if fcntl(fd, F_SETLK, &lock) == -1 {
        close(fd)
        return false
    }
    let pid = "\(getpid())\n"
    _ = pid.withCString { write(fd, $0, strlen($0)) }
    return true
}

func killExisting() {
    let fd = open(lockPath, O_RDONLY)
    guard fd >= 0 else { return }
    var buf = [CChar](repeating: 0, count: 32)
    let n = read(fd, &buf, 31)
    close(fd)
    if n > 0, let pidStr = String(cString: buf, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
       let pid = Int32(pidStr), pid > 0 {
        kill(pid, SIGTERM)
        usleep(100_000)
    }
}

class OverlayWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func mouseDown(with event: NSEvent) {
        NSApp.terminate(nil)
    }
}

private func makeLabel(_ text: String, size: CGFloat, weight: NSFont.Weight = .regular,
                       color: NSColor, maxLines: Int = 1) -> NSTextField {
    let label = NSTextField(labelWithString: text)
    label.font = NSFont.systemFont(ofSize: size, weight: weight)
    label.textColor = color
    label.alignment = .center
    label.maximumNumberOfLines = maxLines
    return label
}

func makeOverlayContent(message: String, frame: NSRect) -> NSView {
    let container = NSView(frame: NSRect(origin: .zero, size: frame.size))
    container.autoresizingMask = [.width, .height]

    let stack = NSStackView()
    stack.orientation = .vertical
    stack.alignment = .centerX
    stack.spacing = 16
    stack.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(stack)

    let accent = NSColor(red: 0.85, green: 0.55, blue: 0.2, alpha: 1.0)
    stack.addArrangedSubview(makeLabel("◉", size: 48, color: accent))
    stack.addArrangedSubview(makeLabel("Claude Code", size: 42, weight: .bold, color: .white))
    if !message.isEmpty {
        stack.addArrangedSubview(makeLabel(message, size: 24, weight: .medium,
                                           color: .white.withAlphaComponent(0.85), maxLines: 3))
    }
    stack.addArrangedSubview(makeLabel("Press any key or click to dismiss", size: 14,
                                       color: .white.withAlphaComponent(0.5)))

    NSLayoutConstraint.activate([
        stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
        stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        stack.widthAnchor.constraint(lessThanOrEqualToConstant: 600)
    ])

    return container
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var windows: [OverlayWindow] = []
    var sound: NSSound?
    let message: String
    let autoDismissSeconds: Int?

    init(message: String, autoDismissSeconds: Int?) {
        self.message = message
        self.autoDismissSeconds = autoDismissSeconds
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        playSound()

        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { _ in
            self.dismiss()
            return nil
        }

        windows = NSScreen.screens.map(makeWindow(for:))

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.3
            windows.forEach { $0.animator().alphaValue = 1.0 }
        }

        if let seconds = autoDismissSeconds {
            DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(seconds)) {
                self.dismiss()
            }
        }

        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeWindow(for screen: NSScreen) -> OverlayWindow {
        let w = OverlayWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
        w.setFrame(screen.frame, display: true)
        w.level = .screenSaver
        w.isOpaque = false
        w.backgroundColor = NSColor.black.withAlphaComponent(0.75)
        w.ignoresMouseEvents = false
        w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        w.contentView?.addSubview(makeOverlayContent(message: message, frame: screen.frame))
        w.alphaValue = 0
        w.orderFrontRegardless()
        return w
    }

    private func dismiss() {
        guard !windows.isEmpty else { return }
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.2
            for w in self.windows {
                w.animator().alphaValue = 0
            }
        }, completionHandler: {
            NSApp.terminate(nil)
        })
    }

    private func playSound() {
        guard let sound = NSSound(contentsOfFile: soundPath, byReference: true) else {
            NSSound.beep()
            return
        }
        self.sound = sound
        sound.play()
    }
}

// --- CLI ---
var message = "응답 완료 — 입력 대기 중"
var autoDismiss: Int? = nil

var args = CommandLine.arguments.dropFirst()
while let arg = args.first {
    args = args.dropFirst()
    switch arg {
    case "-m", "--message":
        if let val = args.first {
            message = val
            args = args.dropFirst()
        }
    case "-t", "--timeout":
        if let val = args.first, let sec = Int(val) {
            autoDismiss = sec
            args = args.dropFirst()
        }
    case "-h", "--help":
        print("""
        Usage: ClaudeCodeDoneOverlay [options]
          -m, --message <text>    Message to display (default: "응답 완료 — 입력 대기 중")
          -t, --timeout <sec>     Auto-dismiss after N seconds (default: manual dismiss)
          -h, --help              Show this help
        """)
        exit(0)
    default:
        break
    }
}

killExisting()
guard acquireLock() else { exit(0) }

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate(message: message, autoDismissSeconds: autoDismiss)
app.delegate = delegate
app.run()
