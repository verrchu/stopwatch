# Time tracker for macOS

**Status** — [Step 1](https://github.com/verrchu/time-tracker-macos/issues/4) is a local macOS
app with one timer shared across floating panels on every display.

[Browse the app’s history](CHANGELOG.md) to compare screenshots, controls and behavior over time.

I want to keep track of my time without leaving the app or desktop where I’m working.

## Confirmed requirements

- I can track time on macOS and see it in an overlay.
- The overlay stays visible above other apps, even when I switch apps or bring another window to
  the front.
- The overlay follows the active macOS desktop (Space) automatically. I don’t have to reopen it on
  each desktop.
- Each screen in an extended desktop shows the same timer. I can control the shared session
  from any display and position the panels independently.
- I can quit the app from the macOS menu bar.

## Example workflow

Start with the overlay visible on Desktop 1 while tracking time.

1. Switch from a text editor to a browser whose window covers the same area. The overlay stays
   visible above the browser.
2. Switch to Desktop 2. The overlay appears there automatically and continues showing the same
   tracking session.
3. Switch back to Desktop 1. The overlay is still visible and the tracked time hasn’t reset.

## Run the timer

Use macOS 26 or later and Xcode or Command Line Tools with Swift 6.2+ and the macOS 26+ SDK.
From the repository root, run

```sh
./run.sh
```

The script builds as needed and opens `dist/Time Tracker.app`. A Liquid Glass panel appears near
the top-right corner of each display. The app has no Dock icon or main window.

- Click **Start** on any display to count up from `00:00:00` in hours, minutes and seconds.
- **Stop** pauses tracking everywhere. **Resume** on any panel picks up where you left off.
  Even runs shorter than a second count toward the total.
- Drag the time to move a panel within its screen while the timer is running or stopped.
  Each panel keeps its own position across apps and Spaces.
- Attach a display to add a panel showing the current session. Disconnect it to remove just
  that panel. New panels and each fresh launch start at the top right.
- Click the timer icon in the macOS menu bar and choose **Quit** to close all panels.
  You can also Control-click or right-click the time on any panel and choose **Quit Time Tracker**.

The timer counts elapsed time during sleep while running. Quitting discards the session.
Running the script again leaves an open session intact. Quit first to try a changed build.
The overlay targets ordinary windows and Spaces. Full-screen apps and higher-level windows may
affect visibility.

## Open questions

Beyond Step 1, these product choices remain open.

- **Drawing the overlay** — Should I also be able to resize the timer or draw freely on the screen?
- **Tracking time** — What starts and stops tracking? Should I be able to assign time to a task or
  project?
- **Display** — What should the overlay show while tracking is active or idle?
- **Interaction** — Should the overlay have timer controls, let clicks pass through to the app
  underneath, or support both?
- **Full-screen apps** — How should the overlay behave when an app enters or leaves full screen?

## Development

Run `./build.sh` to build the locally signed app without launching it. The script uses Swift
Package Manager and an ad hoc signature for this Mac. Run `swift test` to check interval
accumulation, shared controls, display rollovers, independent placement and the menu bar item.

We chose Swift for time tracking, SwiftUI for native Liquid Glass controls and AppKit for the
floating panel across Spaces. See [the technology decision](research/macos-stack.md) for
alternatives, macOS support and parallel development. The
[Control Center comparison](research/control-center-glass.md) covers the timer’s glass, edge
and legibility over other apps.

The project owner directs the product. AI agents turn specifications, feature requests and bug
reports into GitHub issues, reviewed pull requests and merged changes. See the
[development guidelines](GUIDELINES.md) for the workflow.
