import AppKit
import PomodoroCore
import SwiftUI

@main
@MainActor
final class PomodoroApp: NSObject, NSApplicationDelegate, ObservableObject {
  @Published private(set) var timer = Pomodoro()
  @Published private(set) var now = ContinuousClock.now
  @Published var soundEnabled = !UserDefaults.standard.bool(forKey: "muted") {
    didSet { UserDefaults.standard.set(!soundEnabled, forKey: "muted") }
  }

  private lazy var item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  private let popover = NSPopover()
  private var ticker: Timer?

  static func main() {
    let app = NSApplication.shared
    let delegate = PomodoroApp()
    app.setActivationPolicy(.accessory)
    app.delegate = delegate
    withExtendedLifetime(delegate) {
      app.run()
    }
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    for phase in Pomodoro.Phase.allCases {
      timer.setMinutes(UserDefaults.standard.integer(forKey: phase.rawValue), for: phase)
    }
    popover.behavior = .transient
    popover.contentViewController = NSHostingController(rootView: TimerView(app: self))
    item.button?.target = self
    item.button?.action = #selector(togglePopover)
    item.button?.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
    NSWorkspace.shared.notificationCenter.addObserver(
      self, selector: #selector(tick), name: NSWorkspace.didWakeNotification, object: nil)
    refresh()
    DispatchQueue.main.async { self.showTimer() }
  }

  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    showTimer()
    return true
  }

  func setMinutes(_ minutes: Int, for phase: Pomodoro.Phase) {
    timer.setMinutes(minutes, for: phase)
    UserDefaults.standard.set(timer.minutes(for: phase), forKey: phase.rawValue)
    refresh()
  }

  func toggleTimer() {
    let wasRunning = timer.isRunning
    tick()
    if wasRunning && timer.isReady { return }
    timer.toggle(at: now)
    refresh()
  }

  func reset() {
    timer.reset()
    refresh()
  }

  func skip() {
    timer.skip()
    refresh()
  }

  @objc private func togglePopover() {
    if popover.isShown {
      popover.performClose(nil)
    } else {
      showTimer()
    }
  }

  private func showTimer() {
    guard let button = item.button, !popover.isShown else { return }
    tick()
    popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    popover.contentViewController?.view.window?.makeKey()
  }

  @objc private func tick() {
    now = .now
    if timer.finishIfNeeded(at: now), soundEnabled {
      NSSound(named: "Glass")?.play()
    }
    refresh()
  }

  private func refresh() {
    if timer.isRunning && ticker == nil {
      let update = Timer(
        timeInterval: 1, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
      RunLoop.main.add(update, forMode: .common)
      ticker = update
    } else if !timer.isRunning {
      ticker?.invalidate()
      ticker = nil
    }

    guard let button = item.button else { return }
    let symbol: String
    let title: String
    let description: String
    if let finished = timer.lastFinished {
      symbol = "checkmark.circle.fill"
      title = "Done"
      description = "\(finished.rawValue) complete. Start \(timer.phase.rawValue.lowercased())"
    } else if timer.isReady {
      symbol = timer.phase == .focus ? "timer" : "leaf"
      title = ""
      description = "Pomodoro · Start \(timer.phase.rawValue.lowercased())"
    } else {
      let activeSymbol = timer.phase == .focus ? "timer" : "leaf.fill"
      symbol = timer.isRunning ? activeSymbol : "pause.circle"
      title = timer.timeText(at: now)
      let state = timer.isRunning ? "remaining" : "paused"
      description = "\(timer.phase.rawValue) · \(title) \(state)"
    }
    button.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
    button.imagePosition = title.isEmpty ? .imageOnly : .imageLeading
    button.title = title.isEmpty ? "" : " " + title
    button.toolTip = description
    button.setAccessibilityLabel(description)
  }
}
