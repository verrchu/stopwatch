# Task switching and the menu bar timer in Klokki Slim

**24 December 2026 · [Issue #58][issue] · Klokki Slim 1.3.8 (build 50)**

Klokki Slim separates two decisions. **Play or Pause** controls the current task. **Recent**
puts other tasks within reach when work changes. Stopwatch could borrow this separation while
keeping Play available to anyone who never names a task.

## What we could see

**Read-only inspection.** The Timer window showed a large duration beside a button, start and
end controls and a task list with times per row. All, Recent and Archive organized the list.
The Tracking menu offered separate Start Timer and Pause Timer commands. A bundled shortcut
label describes one action to start or pause the current task. We left tracking, entries and
settings untouched.

**Published examples.** The [Slim listing][store] shows Play beside the task name and on task
rows. A [running example][running] shows Pause in the menu bar, on the main control and on the
active row. The header pairs the start time with “Now”. The listing also shows Play beside
a nonzero duration and two times, so a stopped interval can stay visible.

**History.** In [Reports][store] you can filter by project or date, edit session times and
total selected intervals. [Klokki’s tutorials][demos] also cover adding past intervals manually.
That requires no second running timer. We did not verify the exact steps in Slim.

## The timer in the menu bar

Slim puts a [one-click control][running] next to elapsed time, saving a trip to the task list
just to pause. Bundled labels suggest it can show the session alone, today’s total, or the
session paired with today’s time on this task or across all tasks. They also mention optional
seconds. We did not verify defaults. The [1.3.1 release notes][store] also list a task’s total.

Two small readings can be hard to distinguish. [Apple][status] warns that a crowded menu bar
can hide a status item. Stopwatch keeps two large readings in its [floating timer][watch].
At the time of this study Total counted all work since launch, which could span midnight
or start halfway through a day. The [current app](../README.md#start-or-switch-tasks) counts
each task separately.

## Returning to a task

The main control and the highlighted row suggest **one active task at a time**. We did not
verify whether pressing Play on B while A runs pauses A automatically, requires pausing A first
or allows concurrent timers. Recent and the row’s Play button offer a way back to A. Whether
Slim then creates a fresh session or extends the previous one remains open.

This synthetic example assumes an explicit pause before each switch and no rounding.

| Work interval | Session | Task A so far | Task B so far | All work |
| --- | ---: | ---: | ---: | ---: |
| A, 09:00–09:10 | 10 min | 10 min | 0 min | 10 min |
| B, 09:10–09:15 | 5 min | 10 min | 5 min | 15 min |
| A, 09:15–09:18 | 3 min | 13 min | 5 min | 18 min |

After returning to A, “Total” could mean 13 or 18 minutes. A clear label matters.

## What can stay out of the way

The [free Slim app][store] supports manual tracking. Billing and integrations are optional
in-app purchases. The [running example][running] shows a top-level task without a client folder.
[Full Klokki][maker] adds rule-based automatic tracking. Both current versions remain available
without further support or updates.

## Ideas to test in Stopwatch

> **25 December 2026 · Design decision.** The [selected design](task-switching.md) supersedes
> the combined Total proposed below. Each task keeps only its own total. Switching resets
> Session to zero and restores the chosen task’s time. The
> [current app](../README.md#start-or-switch-tasks) also requires a name to start work.

- **Make tasks optional.** Let Play start unnamed work. Picking B from a recent list could end
  A and start B at one instant, resetting Session and preserving Total across all tasks. Keeping
  subtotals in the menu costs an extra click to check a task’s time.
- **Preserve Pause and Break.** A direct toggle saves a click but skips that choice. Keep the
  choice when stopping. Skip it on a deliberate task switch because work continues. Browsing
  tasks should leave the timer alone.
- **Try one optional inline reading.** Compare the icon alone with an icon plus Session in
  fixed-width digits. Keep the click for opening the menu to avoid accidental pauses. Check
  legibility with seconds on and off. Can someone tell elapsed time from the system clock at a
  glance? Keep the large overlay available even if the menu bar gets crowded.

[issue]: https://github.com/verrchu/stopwatch/issues/58
[watch]: ../README.md#start-take-a-break-or-pause
[store]: https://apps.apple.com/us/app/klokki-slim-time-tracking/id1459795140?mt=12
[maker]: https://klokki.com/
[running]: https://www.idownloadblog.com/2020/04/08/time-trackers-for-mac-log-hours-work/#klokki
[demos]: https://www.youtube.com/channel/UCzmoGyYC6lD8uUT3c5NbEYA
[status]: https://developer.apple.com/documentation/appkit/nsstatusbar
