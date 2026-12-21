# Menu Bar Pomodoro

A small macOS timer that shows the time left in your menu bar. Click **Start focus**,
then click outside the panel to get back to work. The countdown stays visible.

> **Project note**
>
> This app is purely vibe coded. I’ll only test the UX. I haven’t checked any of
> the code. Automated tests cover the timer logic.

## Using the timer

- Click the menu bar timer to open the controls. Press **Space** with the panel
  open to start, pause, or resume.
- Focus for **25 minutes**, then take a **5-minute break**. Each completed focus
  session fills a dot. After four, the next break lasts **15 minutes**.
- When time runs out, the menu bar shows **Done** and a chime plays if sound is
  enabled. Start the next phase when you’re ready.
- The circular arrow resets the current phase. Skip moves between focus and
  break without counting unfinished work.
- Click the speaker to mute the chime. Use the gear to set each duration from
  1 to 60 minutes. Changes take effect on the next start or reset.

Time keeps passing while your Mac sleeps. Quitting clears the current cycle.
Only durations and sound preferences are saved locally. The app has no network
requests, accounts, or analytics.

## Build and run

Use macOS 13 or later with Xcode 16 or later and its command line tools.
From the repository directory, run `make run`. This builds and opens
`.build/Pomodoro.app` with a local signature. To keep it, quit the app
and drag it into Applications. There’s no Dock icon.

Run `make test` for the timer tests. The build uses Swift, SwiftUI and AppKit
without third-party packages.
