# Seven Mac timers and how they handle interruptions

**24 December 2026 · [Issue #61][study] · [Original shortlist](macos-timer-shortlist.md)**

**Try one active task with a quick way back.** Start immediately with Play. Offer a name later.
Open Stopwatch’s menu and choose a recent task to switch. Put the task you just left first
in the list. Keep the two large readings on the overlay and let people ignore tasks entirely.

This is a proposal for a prototype. The evidence comes from Mac documentation, store listings
and developer screenshots. We did not install the apps or create accounts. The suggestions
follow [Stopwatch’s product scope][scope] and would run locally on an Apple M-series Mac, free
of charge and without sign-in, sync or telemetry.

## What to try first

> **25 December 2026 · Design decision.** The [current app](../README.md#start-or-switch-tasks)
> requires a name for the first task. The unnamed starts below were an earlier proposal.

| Decision | Candidate interaction | Trade-off |
| --- | --- | --- |
| Start | [Toggl](#toggl) lets you fill in details later. | Unnamed entries look alike. |
| Switch | [Timetracker](#timetracker) stops the previous task. | A misclick can split a session. |
| Return | [Don’t Forget](#dont-forget) offers the last task. | Long names can crowd the digits. |
| Break | [Balance](#balance) separates Break and Clock Out. | A call can continue during a lock. |

Keep **Play** as the only action needed to begin. The [timer’s Pause button][controls] opens
a choice while work keeps counting. A one-click stop would be faster but would need somewhere
else for Break. Test task switching separately from that choice so returning to a task never
requires a detour through Pause.

> **26 December 2026.** [Pause in the task list](../README.md#start-or-switch-tasks)
> now stops work immediately. The timer still offers Break or Pause.

### What the numbers would mean

> **25 December 2026 · Design decision.** The [selected design](task-switching.md) supersedes
> the combined Total proposed below. Each task keeps only its own total. In this example,
> Writing ends at 13 minutes and Reading at 5. The widget shows 3 minutes for Session
> and 13 minutes for Task total when Writing is selected.

Keep **Session** for the current uninterrupted stretch and **Total** for all work since launch.
Try starting a fresh session on each switch. Show task subtotals in the menu beside their
names. Replacing Total with a task subtotal could make the timer appear to run backwards.

Try the same synthetic intervals as the [Klokki Slim study][klokki], switching directly
between tasks this time. Add a five-minute break at the end.

| Example after each interval | Session | Total | Writing | Reading |
| --- | ---: | ---: | ---: | ---: |
| Write for 10 minutes | 10 min | 10 min | 10 min | 0 min |
| Switch to reading for 5 minutes | 5 min | 15 min | 10 min | 5 min |
| Return to writing for 3 minutes | 3 min | 18 min | 13 min | 5 min |
| Take a 5-minute break | 3 min | 18 min | 13 min | 5 min |

At the time of this comparison, Stopwatch had no task picker and counted breaks in a
small bubble. The [current task controls](../README.md#start-or-switch-tasks) keep each
task’s own total. The [break timer][controls] shows Elapsed and Allotted side by side.

## Don’t Forget

The [Mac app][forget] shows the current task and timer in the menu bar and an optional
floating window. Open the panel with Control–Option–D and press Command–1 through Command–9
to start or switch. Command–P pauses or resumes. Shift–Command–Return completes the task.
The [Mac screenshots][forget-store] show Complete and Pause in the panel. You can confirm the
new task there without opening the main window. The floating window’s controls are unclear.

Switching saves the previous task’s time and steps. The [Up Next list][forget-next] puts that
task first. Tracking and switching are free with no separate account. The [listing][forget-store]
puts Siri and Shortcuts automation in Pro.

**Stopwatch test.** Switch between two long, similarly named tasks. Try a short label above
the readings and a full name in the menu. Ask which task is running and how to get back.
Reject a layout that shrinks the digits or hides the distinguishing end of a name.

## Timetracker

In the [Mac menu bar][tracker], choosing Reading stops Writing. Choosing Writing again stops
Reading. The [Mac screenshots][tracker-store] show individual time ranges under History and
aggregates under Statistics. Look for two Writing intervals separated by Reading in the day
view. That sequence follows from the documented switches, though we could not verify grouping
of repeated names. The setup guide calls for an account.

The [product guide][tracker-guide] also describes an opt-in mode with up to five activities at
once. Statistics counts each overlapping minute once. The [free plan][tracker-plan] includes
this mode and editable history. The location of that setting on Mac is unverified.

**Stopwatch test.** Run the example above. Switch only when someone chooses a different task.
Opening and dismissing the menu or choosing the current task should leave Session intact.
With one active task the subtotals add up, but a call taken while reading has to go to one
activity or the other.

## Balance

[Clocking in][balance-help] opens a session that can contain several work blocks and breaks.
Clocking out ends the session. The [Mac listing][balance-store] shows End Break and Clock Out
as separate actions. With automatic breaks enabled, locking the Mac starts a break. With them
disabled, version 2.5 added the option to classify the time away after unlocking. A lock alone
therefore tells you little about whether someone has finished working.

[Balance][balance] runs without an account. Its listing describes seven days of history in
the free log’s day view. The sources do not establish which break settings require an upgrade.

**Stopwatch test.** Compare a five-minute lock during a call with five minutes away for coffee.
Try offering a choice on return to keep counting work or treat that interval as a break.
A prompt can interrupt a call. Compare it with the [manual choice][controls].
If already paused or on break, keep that state and skip any prompt.

## Tiny Timekeeper

The [Mac listing and screenshots][tiny] show Play or Pause beside Reset below the digits in
Normal mode. Compact mode hides that row in the picture. The developer describes dragging
anywhere on the window. Version 1.2 made floating optional and added a menu bar display.
The app requires no account. The listed purchase is a tip.

A picture cannot show whether a drag starting on a button cancels its click. Hiding controls
also makes their location harder to discover.

**Stopwatch test.** Keep the action button visible. Check the [existing drag rule][press] by
moving four points from Play and back before releasing. The timer should stay stopped. A
stationary click on Play should start it, and clicking digits should do nothing. Dragging
Pause while running should leave the choice closed. Repeat the [pointer tests][press-tests]
if a task label changes the layout.

## mTimer Lite

Open Dashboard from the File menu to see one row per timer. An up arrow marks a running
stopwatch. A paused one has no arrow. Pause one row before starting another, and enable the
optional Dock count to spot two running timers. The [mTimer 7 guide][guide] shows these
controls on pages 6 and 12. The count warns of overlap only after it starts.

**Naming in Lite is uncertain.** The [App Store listing][mtimer] includes naming in Lite.
The [guide’s edition table on page 13][guide-editions] puts the name field and custom colors
in Pro. Both sources include floating windows, Dashboard and the Dock count in Lite.

**Stopwatch test.** Start Writing on one display and select Reading on another. Both panels
should show Reading. Under the [selected design](task-switching.md), after ten seconds
Reading should have gained ten seconds and Writing should stay fixed.
Mark the active task in the menu. [Launching Stopwatch][run] doesn’t add it to the Dock,
and a shortcut you put there doesn’t show a timer count.

## Tim

[Tim][tim] supports keyboard control without an account. Its [free edition][tim-pro] allows
three tasks. Start an existing task, then use the shortcut to edit the active or last record.
The [Mac release notes][tim-store] also describe changing a record’s task while it runs.

Can you start unnamed work and label it later entirely by keyboard? **Unverified.** The
[developer help][tim-help] allows omitting a title when creating a task via a deprecated
link. Starting a timer via a link uses a task ID. Neither establishes that the regular
interface supports starting without a task or every step of reassignment from the keyboard.

**Stopwatch test.** Start at zero without a name. At 30 seconds, assign Writing using only
the keyboard. Both readings should keep ticking, with the first 30 seconds credited to Writing.
Labeling later risks changing the wrong interval. Escape should cancel without stopping time.

## Toggl

[Toggl Track for Mac][toggl-mac] lets you start first and fill in details later. An entry
without a project uses the default workspace. With a recent row visible in List view, hover
and click Play once to reuse its details. Command–O continues the last entry in Timer mode.
A preference can add a prompt if a different timer is running.

[Toggl requires an account][toggl]. A description is enough to identify personal work without
a client or project. Formal [Tasks and billable status][toggl-fields] are paid features.
[Premium and Enterprise workspaces][toggl-required] can require fields before a timer stops.

**Stopwatch test.** Put a visible Play button next to each recent name. Return to Writing
from Reading in one selection, then repeat by keyboard. A control that only appears on hover
saves space but gives little indication that a row can restart work.

[study]: https://github.com/verrchu/stopwatch/issues/61
[scope]: https://github.com/verrchu/stopwatch/issues/62
[klokki]: klokki-slim.md#returning-to-a-task
[controls]: ../README.md#start-take-a-break-or-pause
[run]: ../README.md#run-the-timer
[press]: ../Sources/Stopwatch/TimerPress.swift
[press-tests]: ../Tests/StopwatchTests/TimerPressTests.swift
[forget]: https://dontforget.francescoleoni.com/mac
[forget-store]: https://apps.apple.com/us/app/dont-forget-adhd-task-timer/id6759551127?platform=mac
[forget-next]: https://dontforget.francescoleoni.com/
[tracker]: https://timetracker.live/macos
[tracker-store]: https://apps.apple.com/us/app/timetracker-24h-life-tracker/id6759815260?platform=mac
[tracker-guide]: https://timetracker.live/blog/track-all-24-hours-of-your-day
[tracker-plan]: https://timetracker.live/pricing
[balance-help]: https://balance.software/help
[balance-store]: https://apps.apple.com/us/app/balance-focus-time-tracker/id1637311725?platform=mac
[balance]: https://balance.software/
[tiny]: https://apps.apple.com/us/app/tiny-timekeeper/id6758891412?mt=12
[guide]: https://www.philmarinucci.com/mtimer/mTimer7_UserGuide.pdf#page=6
[guide-editions]: https://www.philmarinucci.com/mtimer/mTimer7_UserGuide.pdf#page=13
[mtimer]: https://apps.apple.com/us/app/mtimer/id1487464994?mt=12
[tim]: https://tim.neat.software/
[tim-pro]: https://tim.neat.software/pro
[tim-help]: https://tim.neat.software/help
[tim-store]: https://apps.apple.com/us/app/time-tracker-invoicing-tim/id1449619230?mt=12
[toggl-mac]: https://support.toggl.com/en-us/article/toggl-track-desktop-app-for-macos-1669b8x/
[toggl]: https://toggl.com/apps/desktop
[toggl-fields]: https://support.toggl.com/en-us/article/creating-a-time-entry-wg8nug/
[toggl-required]: https://support.toggl.com/en-us/article/required-fields-for-time-entries-cubz7t/
