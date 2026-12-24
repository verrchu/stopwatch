# Stopwatch for macOS

Track your time without leaving the app or desktop you’re working in. **Session** shows
how long you’ve worked since the last start. **Total** adds up every session since launch,
including the one in progress. Both times appear side by side in large `HH:MM:SS` digits.
When you pause, a small glass bubble below Session shows a cup and the length of your break.

[See the current timer](CHANGELOG.md#dark-glass) or
[browse the full history](CHANGELOG.md) to compare layouts, controls and behavior over time.

## Run the timer

Use macOS 26 or later and Xcode or Command Line Tools with Swift 6.2+ and the macOS 26+ SDK.
From the repository root, run

```sh
./run.sh
```

The script builds as needed and opens `dist/Stopwatch.app`. A Liquid Glass capsule appears
near the top-right corner of each display. The app has no Dock icon or main window.

## Appearance

The timer and break bubble share the same dark glass and white text in both Light Mode
and Dark Mode. A thin highlight follows the top and bottom edges of each capsule.
The glass picks up colors from the window underneath. The menu bar icon follows macOS.

White text can be harder to read over a bright document. Drag the timer over a darker
area, or use **Increase Contrast** in macOS for a darker backing. **Reduce Transparency**
makes the backing opaque. Both settings apply to the main timer and the break bubble.

## Confirmed requirements

Click the symbol, a reading or the surrounding glass on any display. Each click updates every
copy. The capsule and break bubble act as one accessible button with all visible times and the
next action.

| Symbol | State | What a click does |
| --- | --- | --- |
| White play triangle | Ready | Start the first session and the total at zero |
| Waveform on mint | Running | Freeze the work readings and start a break |
| Pause bars on amber | Paused | Hide the bubble, start a new session and continue Total |

Session and Total tick together every second. Pausing ends the session and rounds its duration
to the nearest second, with half a second rounding up. For example, pause after 10.75 seconds
and Session shows 11 seconds. Total gains those same 11 seconds. When you start again, both
readings wait a full second before their next tick.

Each pause starts a fresh break at `00:00`. Session keeps the duration of your last work
period and Total stays fixed. Only the bubble counts up. It shows `MM:SS` for the first
hour, then switches to `HH:MM:SS`. Starting again resets Session to zero and hides the
bubble. Time your Mac spends asleep counts toward work while running and toward the break
while paused.

- The capsule floats above ordinary windows and follows the active Space as you switch desktops.
  Full-screen apps and higher-level windows may affect visibility.
- Drag the capsule or its bubble to move just that copy within its screen. Each copy keeps
  its own position across apps and Spaces. Near the bottom edge it moves up just enough to
  show the bubble. Dragging leaves the timer running or paused as before.
- Connect another display in extended mode to add a capsule showing the same readings.
  Disconnecting it removes only that copy. New capsules start at the top right.
- To quit, click the Stopwatch icon in the macOS menu bar and choose **Quit**. You can also
  Control-click or right-click any capsule and choose **Quit Stopwatch**.

Quitting closes all capsules and clears all times. Running the script again leaves an open
timer intact. Quit first to try a changed build.

## Example workflow

Start the timer in your editor on Desktop 1. Switch to a browser on Desktop 2 and back again.
The timer follows you and keeps counting. Pause from either display, take a five-minute break,
then click again to start a new session.

| Moment | Session | Total | Break bubble |
| --- | --- | --- | --- |
| Before starting | `00:00:00` | `00:00:00` | Hidden |
| Pause after ten minutes | `00:10:00` | `00:10:00` | `00:00` |
| Five minutes into the break | `00:10:00` | `00:10:00` | `05:00` |
| Start the next session | `00:00:00` | `00:10:00` | Hidden |
| Work for two more minutes | `00:02:00` | `00:12:00` | Hidden |
| Pause again | `00:02:00` | `00:12:00` | `00:00` |

## Open questions

- **Drawing the overlay** — Should I also be able to resize the timer or draw freely on the screen?
- **Tracking time** — Should I be able to assign time to a task or project?
- **Full-screen apps** — How should the overlay behave when an app enters or leaves full screen?

## Development

Run `./build.sh` to build the locally signed app without launching it. The script uses Swift
Package Manager and an ad hoc signature for this Mac. Run `swift test` to check session resets,
rounding, synchronized ticks, total accumulation, breaks, display sharing, clicks, drags,
placement, the menu bar item and accessibility settings for the glass.

We chose Swift for time tracking, SwiftUI for native Liquid Glass controls and AppKit for the
floating panels across Spaces. See [the technology decision](research/macos-stack.md) for
alternatives, macOS support and parallel development. The
[Control Center comparison](research/control-center-glass.md) covers the original capsule.
The [volume bubble study](research/volume-bubble.md) compares the two-reading timer with
macOS and BetterDisplay and explains the choice of dark glass.

The project owner directs the product. AI agents turn specifications, feature requests and bug
reports into GitHub issues, reviewed pull requests and merged changes. See the
[development guidelines](GUIDELINES.md) for the workflow and
[Computer Use approvals](research/computer-use-approvals.md) for desktop testing.
