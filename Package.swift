// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClaudeCodeDoneOverlay",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ClaudeCodeDoneOverlay",
            path: "Sources"
        )
    ]
)
