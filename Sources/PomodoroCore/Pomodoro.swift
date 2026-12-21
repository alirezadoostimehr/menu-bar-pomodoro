import Foundation

/// A manual-start Pomodoro cycle. Elapsed time includes sleep and ignores wall clock changes.
package struct Pomodoro {
  package enum Phase: String, CaseIterable {
    case focus = "Focus"
    case shortBreak = "Short break"
    case longBreak = "Long break"

    package var defaultMinutes: Int {
      switch self {
      case .focus: return 25
      case .shortBreak: return 5
      case .longBreak: return 15
      }
    }
  }

  package typealias Instant = ContinuousClock.Instant

  private enum State {
    case ready
    case running(until: Instant)
    case paused(remaining: Duration)
  }

  package static let minutesRange = 1...60
  package static let roundCount = 4

  package private(set) var phase = Phase.focus
  package private(set) var completedRounds = 0
  package private(set) var lastFinished: Phase?
  private var lengths: [Phase: Int] = [:]
  private var state = State.ready
  private var sessionLength = Duration.seconds(Phase.focus.defaultMinutes * 60)

  package init() {}

  package var isRunning: Bool {
    if case .running = state { return true }
    return false
  }

  package var isReady: Bool {
    if case .ready = state { return true }
    return false
  }

  /// The phase that follows a full session, assuming it is not skipped.
  package var nextPhase: Phase {
    guard phase == .focus else { return .focus }
    return completedRounds + 1 == Self.roundCount ? .longBreak : .shortBreak
  }

  package func minutes(for phase: Phase) -> Int {
    lengths[phase] ?? phase.defaultMinutes
  }

  /// Keeps the length of a running or paused session until it ends or is reset.
  package mutating func setMinutes(_ minutes: Int, for phase: Phase) {
    guard Self.minutesRange.contains(minutes) else { return }
    lengths[phase] = minutes
    if self.phase == phase && isReady {
      sessionLength = .seconds(minutes * 60)
    }
  }

  package func timeText(at now: Instant) -> String {
    let parts = remaining(at: now).components
    let seconds = Int(parts.seconds) + (parts.attoseconds > 0 ? 1 : 0)
    return String(format: "%02d:%02d", seconds / 60, seconds % 60)
  }

  package func fractionRemaining(at now: Instant) -> Double {
    remaining(at: now) / sessionLength
  }

  package mutating func toggle(at now: Instant) {
    if finishIfNeeded(at: now) { return }
    lastFinished = nil
    if isRunning {
      state = .paused(remaining: remaining(at: now))
    } else {
      state = .running(until: now + remaining(at: now))
    }
  }

  package mutating func reset() {
    state = .ready
    sessionLength = .seconds(minutes(for: phase) * 60)
    lastFinished = nil
  }

  /// Skipped focus sessions earn neither a round nor a long break.
  package mutating func skip() {
    if phase == .longBreak { completedRounds = 0 }
    phase = phase == .focus ? .shortBreak : .focus
    reset()
  }

  /// Returns true exactly once per completed session, even after a delayed tick.
  package mutating func finishIfNeeded(at now: Instant) -> Bool {
    guard isRunning, remaining(at: now) == .zero else { return false }
    let previous = phase
    phase = nextPhase
    if previous == .focus { completedRounds += 1 }
    if previous == .longBreak { completedRounds = 0 }
    reset()
    lastFinished = previous
    return true
  }

  private func remaining(at now: Instant) -> Duration {
    switch state {
    case .ready: return sessionLength
    case .running(let deadline): return max(.zero, now.duration(to: deadline))
    case .paused(let remaining): return remaining
    }
  }
}
