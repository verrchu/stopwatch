# Stopwatch for macOS

Track your time without leaving the app or desktop you’re working in. **Session** shows
how long you’ve worked since the last start. **Total** adds up every session since launch,
including the one in progress. Both times appear side by side in large `HH:MM:SS` digits.
A separate clock above the timer shows the current local time.

Choose **Break** to time a break in a small glass bubble, or **Pause** to stop without
tracking time away. Both keep your last session and total visible.

[See the current timer](CHANGELOG.md#local-time) or
[browse the full history](CHANGELOG.md) to compare layouts, controls and behavior over time.

## Run the timer

On the Mac where you built Stopwatch, double-click `dist/Stopwatch.app` in Finder. If you’ve
already run `./run.sh`, you have the app. You don’t need the script to open it again.

To keep a copy outside the repository, copy `Stopwatch.app` from `dist` in Finder. Choose
**Go → Home**, create an **Applications** folder there if needed and paste the app into it.
Double-click that copy to launch. Look for a Liquid Glass capsule near the top-right corner of
each display and a Stopwatch icon in the menu bar. There’s no Dock icon or main window.

**First build.** Use macOS 26 or later and Xcode or Command Line Tools with Swift 6.2+ and the
macOS 26+ SDK. From the repository root, run `./build.sh` to create the app or `./run.sh` to
build and open it.

**Updates are manual.** After getting the latest source, run `./build.sh` again. When you’re
ready to clear Session, Total and any timed break, choose **Quit** in the Stopwatch menu.
Replace the copy in your Applications folder with the new one from `dist` and reopen it.

See [installation and distribution options](research/macos-distribution.md) for the proposed
GitHub download.

## Show or hide the clock

Click the Stopwatch icon in the macOS menu bar and choose **Show Clock** to switch the
clock on or off across all displays. It starts on by default and remembers your choice
after you quit. Changing it leaves your work and break readings alone.

The clock above the left edge of the timer shows 24-hour local time in `HH:mm`. It updates
each minute, even before you start work, while you choose what to do, and during a pause
or break. It follows changes to the system time or time zone.

## Appearance

The timer, clock and break bubble share the same dark glass and white text in both Light Mode
and Dark Mode. A thin highlight follows the top and bottom edges of each capsule.
The glass picks up colors from the window underneath. The menu bar icon follows macOS.

Play, Pause and Back sit on small translucent circles. Break and Pause use the same
subtle edge highlights on wider buttons. Hovering brightens just that control. With
**Reduce Motion** enabled, the highlight changes immediately.

White text can be harder to read over a bright document. Drag the timer over a darker
area, or use **Increase Contrast** in macOS for a darker backing. **Reduce Transparency**
makes the backing opaque. Both settings apply to all three capsules.

## Start, take a break or pause

Click the round **Play** button to start. The white play triangle changes to mint pause
bars. Click that **Pause** button to replace the readings with three controls.
**Work keeps counting while you decide.** You can open the choice on one display and
finish on another.

| Control | Position | What happens |
| --- | --- | --- |
| Back | Mint arrow at the far left | Return to the same running session |
| Break | White cup in place of Session | Freeze both readings and start a break at `00:00` |
| Pause | White bars in place of Total | Freeze both readings without a break timer |

Both **Break** and **Pause** end the session and bring back the white play triangle.
Only **Break** adds a cup bubble below Session. It counts up in `MM:SS` for the first
hour, then `HH:MM:SS`. Click **Play** to start a **new session** at zero.
The bubble disappears and Total continues from its frozen value.

Session and Total tick together. Stopwatch rounds each completed session to the nearest
second, with half a second rounding up. Choose Pause after 10.75 seconds and Session
shows 11 seconds. Total gains those same 11 seconds. Both readings wait one full second
after a new start before their next tick. If your Mac sleeps, the active work or break
timer includes that time. During a pause Session and Total stay fixed.

## Displays and controls

- Only the visible buttons change the timer. Press and release inside the same button.
  Clicking the times, Session or Total headings, divider, gaps, blank glass or cup bubble
  leaves the timer alone.
- The capsule floats above ordinary windows and follows the active Space as you switch desktops.
  Full-screen apps and higher-level windows may affect visibility.
- Drag the clock, timer or break bubble to move them together on that display. Dragging
  from a button also works and leaves any open choice unchanged. Each copy keeps its
  position across apps and Spaces. It shifts down if the clock needs room at the top
  or up if the break bubble needs room at the bottom.
- Connect another display in extended mode to add a capsule showing the same readings.
  Disconnecting it removes only that copy. New capsules start at the top right.
- VoiceOver can read the state, work times and any break time from the round button.
  While choosing, it offers separate Back, Break and Pause buttons with the work readings
  available on the group. The clock has a separate **Local time** label.
- To quit, click the Stopwatch icon in the macOS menu bar and choose **Quit**. You can also
  Control-click or right-click any capsule and choose **Quit Stopwatch**.

Quitting closes all capsules and clears Session, Total and any timed break. Stopwatch
keeps your **Show Clock** setting. Running the script again leaves an open timer intact.
Quit first to try a changed build.

## Example workflow

At 09:00, click **Play** on Desktop 1. Switch to a browser on Desktop 2 and back again.
The timer follows you and keeps counting. Click the round **Pause** button after 9 minutes
55 seconds. Wait five seconds before choosing **Break**. All ten minutes count toward work.

| Moment | Clock | Session | Total | Break bubble |
| --- | --- | --- | --- | --- |
| Before starting | `09:00` | `00:00:00` | `00:00:00` | Hidden |
| Choose Break after ten minutes | `09:10` | `00:10:00` | `00:10:00` | `00:00` |
| Five minutes into the break | `09:15` | `00:10:00` | `00:10:00` | `05:00` |
| Click Play to start the next session | `09:15` | `00:00:00` | `00:10:00` | Hidden |
| Choose Pause after two more minutes | `09:17` | `00:02:00` | `00:12:00` | Hidden |
| Click Play after a three-minute pause | `09:20` | `00:00:00` | `00:12:00` | Hidden |

## Open questions

- **Drawing the overlay** — Should I also be able to resize the timer or draw freely on the screen?
- **Tracking time** — Should I be able to assign time to a task or project?
- **Full-screen apps** — How should the overlay behave when an app enters or leaves full screen?

## Development

Run `./build.sh` to build the locally signed app without launching it. The script uses Swift
Package Manager and an ad hoc signature for this Mac. Run `swift test` to check session resets,
rounding, synchronized ticks, totals, delayed choices, pauses, breaks, display sharing, clicks, drags,
placement, local time changes, the Show Clock preference, the menu bar item, hover highlights
and accessibility settings.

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
