# Stopwatch for macOS

Track one task at a time without leaving the app or desktop you’re working in. **Session**
shows how long you’ve worked since the last start. **Task total** adds up the selected
task’s sessions since launch, including the one in progress. Each task has its own total.
Both times appear side by side in large `HH:MM:SS` digits below the task name and local time.

Choose **Break** to plan 5 to 60 minutes away. Click the white cup to see elapsed and
allotted break time side by side. Choose **Pause** to stop without tracking time away.

![Writing has a 3-minute session and 13 minutes of work. Reading has 5 minutes.][tasks]

[See the current app](CHANGELOG.md#lighter-glass-in-the-task-menu) or
[browse the full history](CHANGELOG.md) to compare layouts, controls and behavior over time.

[tasks]: docs/changelog/issue-82-menu-color.png

## Product commitments

- **Free and open source.** The official Stopwatch app will always be free and open source.
  There are no paid plans, subscriptions or in-app purchases.
- **Local only.** Stopwatch has no accounts or sign-in. All your data stays on your Mac.
  There’s no cloud sync or telemetry. The app keeps tasks and readings in memory and clears
  them when you quit.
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

A Liquid Glass timer appears near the top right of each display. In the menu bar, look for
the same rings and beam in one color. Click that icon to open the task menu.

Stopwatch has no main window. Launching it doesn’t add it to the Dock. If you drag Stopwatch
from Finder to the Dock, the shortcut uses the same icon as Finder.

**To update**, get the latest source and run `./install.sh` again. If the installed copy is
running, the script stops. **Quitting clears all tasks and timer readings.** When ready,
choose **Quit** in the Stopwatch menu, rerun `./install.sh` and reopen Stopwatch in Finder.
The same command updates a copy you previously put in your Applications folder by hand.

See [installation and distribution options](research/macos-distribution.md) for the proposed
GitHub download.

## Start or switch tasks

Each launch starts with an empty list. Until you start a task, Session and Task total show
`--:--:--` and the round **Play** button is disabled.

- **Start from the timer.** Click **Create Task** beside the clock and type a name. Press
  Return or click the mint triangle to create and start the task on every display.
- **Plan tasks in the menu.** Click the rings in the menu bar. Choose **Create Task** for
  the first task or **New Task…** for another. Type a name and click **Create** or press
  Return. The task appears at `00:00:00`. It stays idle until you click its **Play** button.
  Adding a task leaves your selection alone. Work and breaks keep counting.
- **Start or switch from the list.** Click **Play** beside a task. Switching tasks pauses
  the old one and ends any timed break. Each session starts at zero and the task keeps its
  own total. The running task’s **Pause** bars and total turn mint. Hover over a shortened
  name to see it in full.
- **Pause from the list.** Click the running row’s **Pause** button to freeze both readings
  immediately on every display. Use the timer’s own **Pause** to choose a timed break.

Only **Play** and **Pause** respond to clicks in each task row. The menu stays open as
you add tasks, switch or pause. Click outside it or press Escape to close it. While entering
a name, **×** or Escape cancels the draft. Starting your first task clears any competing
drafts on the timers.

Use a unique, nonblank name on one line. Stopwatch trims spaces at the ends and ignores
case when checking for duplicates. If the task is already in the list, use **Play** beside
its name to start it. You can type **Untitled** like any other name.

For example, write for 10 minutes, read for 5 and write for 3 more. The timer shows
**Writing**, Session `00:03:00` and Task total `00:13:00`. Reading stays at `00:05:00`
in the menu. See the [original task switching mockups](research/task-switching.md).

## Local time

The clock beside the task name always shows 24-hour local time in `HH:mm` on every
display. It updates each minute, even before you start work, while you choose a break
duration, and during a pause or break. It also updates when your Mac wakes
or the system time or time zone changes.

## Appearance

The timer and task menu use dark glass and white text in both Light Mode and Dark Mode.
The glass picks up colors from the window underneath. In the menu, a subtle dark tint
helps keep labels readable over white documents. The running row has a darker green
background behind its mint total. A thin highlight follows the top and bottom edges of
the timer. macOS chooses the color of the rings and beam to keep them visible on light
and dark menu bars.

Play, Pause, Back and the cup sit on small translucent circles. Break and Pause use the same
subtle edge highlights on wider buttons. Hovering brightens only enabled buttons. With
**Reduce Motion** enabled, the highlight changes immediately.

If the timer is hard to read over a bright document, drag it to a darker area. You can
also enable **Increase Contrast** in macOS to darken both the timer and the task menu.
**Reduce Transparency** makes the backing opaque.

## Start, take a break or pause

When you [start a task](#start-or-switch-tasks), the round button shows mint pause bars.
Click **Pause** on the timer to replace the readings with three controls.
**Work keeps counting while you decide.** You can open the choice on one display and
finish on another.

| Control | Position | What happens |
| --- | --- | --- |
| Back | Mint arrow at the far left | Return to the same running session |
| Break | White cup in place of Session | Choose how long to spend away |
| Pause | White bars in place of Task total | Freeze both readings without a break timer |

Click **Break** to see a slider and the selected minutes. Each time you open it, the
slider starts at **5 minutes**. Click or drag along the scale to choose 5 to 60 minutes
in five-minute steps. The first interval from 0 to 5 is dimmed. Dragging toward zero
stops at 5. All displays show the same selection.

![Back and a white cup beside a 0–60 slider with 20 minutes selected][picker]

Click the **white cup beside Back** to freeze both work readings and start the break.
**Back** from either screen returns directly to your running session. Pausing or switching
tasks from the list discards an unconfirmed selection.

During a break, **Elapsed** counts up from `00:00:00` and **Allotted** shows the duration
you chose. Both use `HH:MM:SS`, so 60 minutes appears as `01:00:00`. The timer stays the
same size. Blue fills the space behind **Play** and the two readings from left to right.

![Halfway through a 20-minute break with Elapsed at 00:10:00 and Allotted at 00:20:00][halfway]

When the blue fill reaches the right edge, it stays full and Elapsed keeps counting.
There’s no alert or automatic restart. After a pause or at any point in a break, click
**Play** to start a **new session** at zero. Task total continues from its frozen value.
Time away never counts toward work.

[picker]: docs/changelog/issue-75-break-picker.png
[halfway]: docs/changelog/issue-98-halfway.png

Session and Task total tick together. Stopwatch rounds each completed session to the nearest
second, with half a second rounding up. This applies when switching tasks, too. Choose Pause
after 10.75 seconds and Session shows 11 seconds. Task total gains those same 11 seconds.
Both readings wait one full second after a new start before their next tick. If your Mac
sleeps, the active work or break timer includes that time. Paused readings stay fixed.

## Displays and controls

- Press and release inside the same button. Clicking a task name in the list or on the timer,
  a reading, a heading or the divider leaves tracking alone.
- When you click **Create Task** on the timer, the name field takes keyboard focus.
  The timer stays in place and keeps the same glass tint while you type. Starting the task
  or cancelling the draft releases focus.
- The timer floats above ordinary windows and follows the active Space as you switch desktops.
  Full-screen apps and higher-level windows may affect visibility.
- Drag the header or readings to move the timer on that display. Dragging from a button
  moves the timer without pressing the button. Dragging the slider adjusts the duration
  in place. Dragging inside the name field selects text. At a screen edge, the timer
  moves back as soon as you reverse direction.
- Each copy keeps its position across apps and Spaces, even when a break starts or ends.
- Connect another display in extended mode to see the same task and readings there.
  Disconnecting it removes only that copy. New timers start at the top right.
- With VoiceOver, each task in the menu has a **Play** or **Pause** button that includes the
  task name. On the timer, choose **Create task** to reach **Task name**, **Start task** and
  **Cancel new task**. Once a task starts, the round button reports its state, name and
  work times. During a break it also reports **Elapsed** and **Allotted**. While choosing,
  separate Back, Break and Pause buttons share a group with the work readings. Choose
  **Break** to adjust the **Break duration** slider. The cup announces the selected
  duration, such as **Start a 20-minute break**. The clock has a separate **Local time** label.
- To quit, click the Stopwatch icon in the macOS menu bar and choose **Quit**. You can also
  Control-click or right-click the overlay and choose **Quit Stopwatch**.

Quitting closes all overlays and clears the task list, all readings and any timed break.

## Example workflow

Start **Writing** at 09:00. After 9 minutes 55 seconds, click **Pause**, choose **Break**
and set 20 minutes. Click the cup at 09:10. All ten minutes count toward Writing.

| Moment | Clock | Left reading | Right reading | Blue fill |
| --- | --- | --- | --- | --- |
| Start Writing | `09:00` | Session `00:00:00` | Task total `00:00:00` | — |
| Click the cup | `09:10` | Elapsed `00:00:00` | Allotted `00:20:00` | 0% |
| Five minutes in | `09:15` | Elapsed `00:05:00` | Allotted `00:20:00` | 25% |
| Halfway | `09:20` | Elapsed `00:10:00` | Allotted `00:20:00` | 50% |
| One minute over | `09:31` | Elapsed `00:21:00` | Allotted `00:20:00` | 100% |
| Click Play | `09:31` | Session `00:00:00` | Task total `00:10:00` | — |
| Write for two minutes | `09:33` | Session `00:02:00` | Task total `00:12:00` | — |

## Open questions

- **Drawing the overlay** — Should I also be able to resize the timer or draw freely on the screen?
- **Full-screen apps** — How should the overlay behave when an app enters or leaves full screen?

## Development

Run `./build.sh` to build `dist/Stopwatch.app` with Swift Package Manager and an ad hoc signature
for this Mac. Double-click it in Finder or use `./run.sh` to build and open it. Running `./run.sh`
again leaves an open timer intact. Quit first to try a changed build. Neither development script
updates your installed copy.

Run `./Tests/install.sh` to check the app icon, installation and updates in a temporary home
folder without launching Stopwatch. Run `swift test` to check task creation from the timer
and menu, idle rows, direct pauses, competing drafts, name validation, switching, per-task totals,
fresh sessions, rounding, synchronized ticks, delayed choices, the break slider and confirmation,
elapsed and allotted break time, the blue fill at 1× and 2×, clicks, drags, placement, local
time changes, the menu bar icon at 1× and 2×, hover highlights and accessibility settings.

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
