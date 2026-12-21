// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "MenuBarPomodoro",
  platforms: [.macOS(.v13)],
  targets: [
    .target(name: "PomodoroCore"),
    .executableTarget(name: "Pomodoro", dependencies: ["PomodoroCore"]),
    .testTarget(name: "PomodoroCoreTests", dependencies: ["PomodoroCore"]),
  ]
)
