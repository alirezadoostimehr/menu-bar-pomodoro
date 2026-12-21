import PomodoroCore
import Testing

struct PomodoroTests {
  private let start = ContinuousClock.now
  private var timer = Pomodoro()

  @Test mutating func countdownRoundsUpWithoutLosingTimeOnPause() {
    #expect(timer.timeText(at: start) == "25:00")
    timer.toggle(at: start)
    #expect(timer.timeText(at: start + .milliseconds(1)) == "25:00")
    #expect(timer.timeText(at: start + .seconds(1)) == "24:59")
    #expect(timer.fractionRemaining(at: start + .seconds(750)) == 0.5)
    timer.toggle(at: start + .milliseconds(1_499_500))
    let later = start + .seconds(3600)
    #expect(timer.timeText(at: later) == "00:01")
    #expect(timer.finishIfNeeded(at: later) == false)
    timer.toggle(at: later)
    #expect(timer.finishIfNeeded(at: later + .milliseconds(499)) == false)
    #expect(timer.finishIfNeeded(at: later + .milliseconds(500)) == true)
  }

  @Test mutating func delayedUpdateStopsAtNextPhaseAndSignalsOnce() {
    timer.toggle(at: start)
    let wake = start + .seconds(86400)
    #expect(timer.timeText(at: wake) == "00:00")
    #expect(timer.finishIfNeeded(at: wake) == true)
    #expect(timer.finishIfNeeded(at: wake) == false)
    #expect(timer.lastFinished == .focus)
    #expect(timer.isReady)
    #expect(timer.phase == .shortBreak)
    #expect(timer.timeText(at: wake) == "05:00")
    timer.toggle(at: wake)
    #expect(timer.lastFinished == nil)
    #expect(timer.isRunning)
  }

  @Test mutating func fourthFocusEarnsLongBreakThenCycleRestarts() {
    var now = start
    for round in 1...4 {
      #expect(timer.phase == .focus)
      timer.toggle(at: now)
      now += .seconds(1500)
      #expect(timer.finishIfNeeded(at: now) == true)
      #expect(timer.completedRounds == round)
      #expect(timer.phase == (round == 4 ? .longBreak : .shortBreak))
      timer.toggle(at: now)
      now += .seconds(round == 4 ? 900 : 300)
      #expect(timer.finishIfNeeded(at: now) == true)
    }
    #expect(timer.phase == .focus)
    #expect(timer.completedRounds == 0)
  }

  @Test mutating func skippingDoesNotCountAsFinishing() {
    timer.toggle(at: start)
    timer.skip()
    #expect(timer.isReady)
    #expect(timer.lastFinished == nil)
    #expect(timer.completedRounds == 0)
    #expect(timer.phase == .shortBreak)
    timer.skip()
    #expect(timer.phase == .focus)
  }

  @Test mutating func preferencesApplyToNewSessionsAndResets() {
    timer.setMinutes(0, for: .focus)
    #expect(timer.minutes(for: .focus) == 25)
    timer.setMinutes(60, for: .focus)
    timer.toggle(at: start)
    timer.setMinutes(10, for: .focus)
    #expect(timer.timeText(at: start) == "60:00")
    timer.toggle(at: start + .seconds(1))
    timer.setMinutes(20, for: .focus)
    #expect(timer.timeText(at: start) == "59:59")
    timer.reset()
    #expect(timer.isReady)
    #expect(timer.timeText(at: start) == "20:00")
  }
}
