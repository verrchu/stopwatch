# Stopwatch for macOS

Track one task at a time without leaving the app or desktop you’re working in. **Session**
shows how long you’ve worked since the last start. **Task total** adds up the selected
task’s sessions since launch, including the one in progress. Each task has its own total.
Both times appear side by side in large `HH:MM:SS` digits below the task name and local time.

Choose **Break** to time a break in a small glass bubble, or **Pause** to stop without
tracking time away. Both keep your last session and total visible.

![Writing has a 3-minute session and 13 minutes of work. Reading has 5 minutes.][tasks]

[See the current app](CHANGELOG.md#dragging-at-screen-edges) or
[browse the full history](CHANGELOG.md) to compare layouts, controls and behavior over time.

[tasks]: docs/changelog/issue-78-tasks.png

## Product commitments

- **Free and open source.** The official Stopwatch app will always be free and open source.
  There are no paid plans, subscriptions or in-app purchases.
- **Local only.** Stopwatch has no accounts or sign-in. All your data stays on your Mac.
  There’s no cloud sync or telemetry. The app keeps tasks and readings in memory and clears
  them when you quit. It remembers your **Show Clock** preference locally.
- **Mac desktop only.** We support only macOS on Macs with Apple M-series chips. We don’t
  maintain compatibility with Intel Macs, other platforms or older macOS releases.

## Run the timer

Use an M-series Mac running **macOS 26 or later**. The minimum macOS version can rise in future
releases. Install Xcode or Command Line Tools with Swift 6.2+ and the macOS 26+ SDK. From the
repository root, run

```sh
./install.sh
```

This builds Stopwatch and installs it at `~/Applications/Stopwatch.app` on this Mac. The script
creates your Applications folder if needed and requires no administrator access. It never opens
or quits Stopwatch.

In Finder, choose **Go → Home** and open **Applications**. Look for **Stopwatch**, with a
mint beam crossing two rings on a dark blue square. Double-click it to open the timer.

A Liquid Glass timer appears near the top right of each display, with a stopwatch symbol
in the menu bar. Stopwatch has no main window. Launching it doesn’t add it to the Dock.
If you drag Stopwatch from Finder to the Dock, the shortcut uses the same icon as Finder.

**To update**, get the latest source and run `./install.sh` again. If the installed copy is
running, the script stops. **Quitting clears all tasks and timer readings.** When ready,
choose **Quit** in the Stopwatch menu, rerun `./install.sh` and reopen Stopwatch in Finder.
The same command updates a copy you previously put in your Applications folder by hand.

See [installation and distribution options](research/macos-distribution.md) for the proposed
GitHub download.

## Start or switch tasks

Each launch starts with an empty list, no selection and two zero readings.

1. Click the Stopwatch icon in the menu bar and choose **New Task…**. Enter a unique name
   and click **Start** or press Return. Stopwatch trims spaces at the ends and ignores case
   when checking for duplicates. With no task selected, clicking **Play** on the timer
   adds **Untitled** to the list and starts it. You can return to it later.
2. Open the menu to see each task’s time. A mint highlight and **Pause** bars mark the
   running task. Hover over a shortened name to see it in full.
3. Click another task’s name or **Play** button. Stopwatch pauses the previous task and
   starts the chosen one immediately. Session starts at zero and Task total picks up
   where you left off. Switching during a timed break ends the break.

Browsing the menu, cancelling a new task or clicking the running task’s name leaves
tracking alone. Click **Pause** in its row or on the timer to choose Break or Pause.

For example, write for 10 minutes, read for 5 and write for 3 more. The timer shows
**Writing**, Session `00:03:00` and Task total `00:13:00`. Reading stays at `00:05:00`
in the menu. See the [illustrated switching and break flows](research/task-switching.md).

## Show or hide the clock

Click the Stopwatch icon in the macOS menu bar and choose **Show Clock** to switch the
clock on or off across all displays. It starts on by default and remembers your choice
after you quit. Changing it leaves your work and break readings alone.

The clock beside the task name shows 24-hour local time in `HH:mm`. It updates
each minute, even before you start work, while you choose what to do, and during a pause
or break. It follows changes to the system time or time zone. Hiding the clock centers
the name and keeps the timer in place.

## Appearance

The timer, task menu and break bubble use dark glass and white text in both Light Mode
and Dark Mode. The glass picks up colors from the window underneath. A translucent dark
backing keeps the task list readable over bright documents. A thin highlight follows
the top and bottom edges of the timer. The menu bar icon follows macOS.

Play, Pause and Back sit on small translucent circles. Break and Pause use the same
subtle edge highlights on wider buttons. Hovering brightens just that control. With
**Reduce Motion** enabled, the highlight changes immediately.

If the timer is hard to read over a bright document, drag it to a darker area. You can
also enable **Increase Contrast** in macOS to darken both the timer and the task menu.
**Reduce Transparency** makes the backing opaque.

## Start, take a break or pause

Click the round **Play** button to start. The white play triangle changes to mint pause
bars. Click that **Pause** button to replace the readings with three controls.
**Work keeps counting while you decide.** You can open the choice on one display and
finish on another.

| Control | Position | What happens |
| --- | --- | --- |
| Back | Mint arrow at the far left | Return to the same running session |
| Break | White cup in place of Session | Freeze both readings and start a break at `00:00` |
| Pause | White bars in place of Task total | Freeze both readings without a break timer |

Both **Break** and **Pause** end the session and bring back the white play triangle.
Only **Break** adds a cup bubble below Session. It counts up in `MM:SS` for the first
hour, then `HH:MM:SS`. Click **Play** to start a **new session** at zero.
The bubble disappears and Task total continues from its frozen value.

Session and Task total tick together. Stopwatch rounds each completed session to the nearest
second, with half a second rounding up. This applies when switching tasks, too. Choose Pause
after 10.75 seconds and Session shows 11 seconds. Task total gains those same 11 seconds.
Both readings wait one full second after a new start before their next tick. If your Mac
sleeps, the active work or break timer includes that time. Paused readings stay fixed.

## Displays and controls

- On the overlay, only the visible buttons change tracking. Press and release inside the same
  button. Clicking the task name, times, headings, divider or cup bubble leaves tracking alone.
- The timer floats above ordinary windows and follows the active Space as you switch desktops.
  Full-screen apps and higher-level windows may affect visibility.
- Drag the header, timer or break bubble to move them together on that display. Dragging
  from a button also works and leaves any open choice unchanged. The timer stops at the
  screen edge and moves back as soon as you reverse direction during the drag.
- Each copy keeps its position across apps and Spaces. It shifts up if the break bubble
  needs room at the bottom.
- Connect another display in extended mode to see the same task and readings there.
  Disconnecting it removes only that copy. New timers start at the top right.
- VoiceOver can read the state, task, work times and any break time from the round button.
  While choosing, it offers separate Back, Break and Pause buttons with the work readings
  available on the group. The clock has a separate **Local time** label.
- To quit, click the Stopwatch icon in the macOS menu bar and choose **Quit**. You can also
  Control-click or right-click the overlay and choose **Quit Stopwatch**.

Quitting closes all overlays and clears the task list, all readings and any timed break. Stopwatch
keeps your **Show Clock** setting.

## Example workflow

At 09:00, click **Play** on Desktop 1. Switch to a browser on Desktop 2 and back again.
The timer follows you and keeps counting. Click the round **Pause** button after 9 minutes
55 seconds. Wait five seconds before choosing **Break**. All ten minutes count toward work.

| Moment | Clock | Session | Task total | Break bubble |
| --- | --- | --- | --- | --- |
| Before starting | `09:00` | `00:00:00` | `00:00:00` | Hidden |
| Choose Break after ten minutes | `09:10` | `00:10:00` | `00:10:00` | `00:00` |
| Five minutes into the break | `09:15` | `00:10:00` | `00:10:00` | `05:00` |
| Click Play to start the next session | `09:15` | `00:00:00` | `00:10:00` | Hidden |
| Choose Pause after two more minutes | `09:17` | `00:02:00` | `00:12:00` | Hidden |
| Click Play after a three-minute pause | `09:20` | `00:00:00` | `00:12:00` | Hidden |

## Open questions

- **Drawing the overlay** — Should I also be able to resize the timer or draw freely on the screen?
- **Full-screen apps** — How should the overlay behave when an app enters or leaves full screen?

## Development

Run `./build.sh` to build `dist/Stopwatch.app` with Swift Package Manager and an ad hoc signature
for this Mac. Double-click it in Finder or use `./run.sh` to build and open it. Running `./run.sh`
again leaves an open timer intact. Quit first to try a changed build. Neither development script
updates your installed copy.

Run `./Tests/install.sh` to check the app icon, installation and updates in a temporary home
folder without launching Stopwatch. Run `swift test` to check task names, switching, per-task
totals, fresh sessions, rounding, synchronized ticks, delayed choices, breaks, clicks, drags,
placement, local time changes, the Show Clock preference, the menu bar item, hover highlights
and accessibility settings.

We chose Swift for time tracking, SwiftUI for native Liquid Glass controls and AppKit for the
floating panels across Spaces. See [the technology decision](research/macos-stack.md) for
alternatives, macOS support and parallel development. The
[Control Center comparison](research/control-center-glass.md) covers the original capsule.
The [volume bubble study](research/volume-bubble.md) compares the two-reading timer with
macOS and BetterDisplay and explains the choice of dark glass.

The [Mac timer comparison](research/macos-timer-comparison.md) explores task switching,
floating controls and breaks in the seven apps on the
[original shortlist](research/macos-timer-shortlist.md).

The project owner directs the product. AI agents turn specifications, feature requests and bug
reports into GitHub issues, reviewed pull requests and merged changes. See the
[development guidelines](GUIDELINES.md) for the workflow and
[Computer Use approvals](research/computer-use-approvals.md) for desktop testing.

## License

The [Zero-Clause BSD license (0BSD)](LICENSE) lets you use, copy, modify and distribute
Stopwatch for any purpose, including commercial use. You don’t have to give credit, publish
your changes or use the same license for your own work.

This project was generated using AI under human direction. It is provided as is, without any
warranty or commitment to maintenance, support or continued development.
