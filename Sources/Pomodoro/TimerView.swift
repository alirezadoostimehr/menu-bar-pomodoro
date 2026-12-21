import PomodoroCore
import SwiftUI

struct TimerView: View {
  @ObservedObject var app: PomodoroApp
  @State private var showingSettings = false
  @Environment(\.colorScheme) private var colorScheme

  private var timer: Pomodoro { app.timer }
  private var isFocus: Bool { timer.phase == .focus }

  private var accent: Color {
    if colorScheme == .dark {
      return isFocus ? Color(red: 1, green: 0.51, blue: 0.42) : .mint
    }
    return isFocus
      ? Color(red: 0.79, green: 0.25, blue: 0.19) : Color(red: 0.08, green: 0.46, blue: 0.36)
  }

  private var actionTitle: String {
    if timer.isRunning { return "Pause" }
    if !timer.isReady { return "Resume" }
    return isFocus ? "Start focus" : "Start break"
  }

  var body: some View {
    VStack(spacing: 0) {
      header
      if showingSettings {
        settings
      } else {
        dial
        controls
      }
      Spacer(minLength: 0)
      Divider()
      footer
    }
    .padding(.horizontal, 18)
    .frame(width: 310, height: 366)
    .background(Color(nsColor: .windowBackgroundColor))
    .onDisappear { showingSettings = false }
  }

  private var header: some View {
    HStack(spacing: 6) {
      Tomato()
        .frame(width: 23, height: 23)
        .accessibilityHidden(true)
      Text(showingSettings ? "Timer settings" : "Pomodoro")
        .font(.system(size: 15, weight: .semibold, design: .rounded))
      Spacer()
      iconButton(
        app.soundEnabled ? "speaker.wave.2" : "speaker.slash",
        label: app.soundEnabled ? "Mute completion sound" : "Enable completion sound"
      ) {
        app.soundEnabled.toggle()
      }
      iconButton(
        showingSettings ? "checkmark" : "gearshape",
        label: showingSettings ? "Done" : "Timer settings"
      ) {
        showingSettings.toggle()
      }
    }
    .frame(height: 52)
  }

  private var dial: some View {
    ZStack {
      Circle().fill(accent.opacity(0.045))
      Circle().stroke(accent.opacity(0.14), lineWidth: 7)
      Circle()
        .trim(from: 0, to: timer.fractionRemaining(at: app.now))
        .stroke(accent, style: StrokeStyle(lineWidth: 7, lineCap: .round))
        .rotationEffect(.degrees(-90))
      VStack(spacing: 3) {
        Text(timer.phase.rawValue)
          .font(.system(size: 14, weight: .semibold, design: .rounded))
          .foregroundStyle(accent)
        Text(timer.timeText(at: app.now))
          .font(.system(size: 46, weight: .medium, design: .rounded))
          .monospacedDigit()
        HStack(spacing: 6) {
          ForEach(0..<Pomodoro.roundCount, id: \.self) { index in
            Circle()
              .fill(index < timer.completedRounds ? accent : Color.secondary.opacity(0.26))
              .frame(width: 7, height: 7)
          }
        }
        .padding(.top, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(timer.completedRounds) of \(Pomodoro.roundCount) rounds complete")
        .help("Completed focus sessions before the next long break")
      }
    }
    .frame(width: 184, height: 184)
    .padding(.top, 8)
    .padding(.bottom, 23)
  }

  private var controls: some View {
    HStack(spacing: 9) {
      Button(action: app.toggleTimer) {
        Label(actionTitle, systemImage: timer.isRunning ? "pause.fill" : "play.fill")
          .font(.system(size: 14, weight: .semibold))
          .frame(maxWidth: .infinity, minHeight: 40)
          .foregroundStyle(colorScheme == .dark ? Color.black : .white)
          .background(accent, in: Capsule())
          .contentShape(Capsule())
      }
      .buttonStyle(.plain)
      .keyboardShortcut(.space, modifiers: [])
      iconButton("arrow.counterclockwise", label: "Reset timer", size: 40, action: app.reset)
        .disabled(timer.isReady)
      iconButton(
        "forward.end.fill", label: isFocus ? "Skip to short break" : "Skip to focus",
        size: 40, action: app.skip)
    }
  }

  private var settings: some View {
    VStack(alignment: .leading, spacing: 16) {
      ForEach(Pomodoro.Phase.allCases, id: \.self) { phase in
        let minutes = Binding(
          get: { app.timer.minutes(for: phase) },
          set: { app.setMinutes($0, for: phase) })
        HStack {
          Text(phase.rawValue)
          Spacer()
          Text("\(minutes.wrappedValue) min").monospacedDigit().foregroundStyle(.secondary)
          Stepper(phase.rawValue, value: minutes, in: Pomodoro.minutesRange)
            .labelsHidden()
            .accessibilityValue(
              minutes.wrappedValue == 1 ? "1 minute" : "\(minutes.wrappedValue) minutes")
        }
      }
      Text("Changes apply when you start a new session or reset the current one.")
        .font(.callout)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      Button("Done") { showingSettings = false }
        .buttonStyle(.borderedProminent)
        .tint(accent)
        .controlSize(.large)
        .frame(maxWidth: .infinity)
    }
    .padding(.top, 14)
  }

  private var footer: some View {
    HStack {
      if showingSettings {
        Text("\(timer.phase.rawValue) · \(timer.timeText(at: app.now))").monospacedDigit()
      } else if let finished = timer.lastFinished {
        Label("\(finished.rawValue) complete", systemImage: "checkmark.circle")
      } else {
        let next = timer.nextPhase
        Text("Next · \(next.rawValue) · \(timer.minutes(for: next)) min")
      }
      Spacer()
      Button("Quit") { NSApplication.shared.terminate(nil) }
        .buttonStyle(.plain)
        .keyboardShortcut("q")
    }
    .font(.system(size: 12))
    .foregroundStyle(.secondary)
    .frame(height: 43)
  }

  private func iconButton(
    _ symbol: String, label: String, size: CGFloat = 28, action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: size > 28 ? 15 : 14, weight: .medium))
        .frame(width: size, height: size)
        .background(Color.primary.opacity(size > 28 ? 0.075 : 0), in: Circle())
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
    .help(label)
  }
}
