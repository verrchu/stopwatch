# Switching tasks from the menu bar

**25 December 2026 · [Design #69][issue] · [Implemented in #71][build]**

These mockups and notes describe the original task switcher from 25 December 2026.
[Issue #84][clock] later removed **Show Clock**. [Issue #73][first] replaced the automatic
**Untitled** shortcut with a name field. On 26 December, [issue #90][list] separated task
creation from playback in the menu and made Pause immediate there. [Issue #75][picker]
added a duration slider before the cup starts a break. [Issue #98][progress] replaced
the small break bubble with Elapsed, Allotted and a blue fill. See the
[current task controls][controls], [break controls][breaks] and [local time display][time].

In the [chosen design][readings], **Session** measures the latest stretch of work on the
selected task. **Task total** adds up that task’s sessions, including the current one.
Stopwatch doesn’t track, calculate or display a combined total across tasks.

## Selected layout

![Writing selected with a 3-minute session, 13 minutes of Writing and 5 minutes of Reading][tasks]

In [layout A][layout], a dark glass surface encloses the task name and timer. The optional
clock sits to the left of the plain title. Hiding the clock centers the name. The two large
readings stay side by side. Every display shows the same selection and readings.

Click the Stopwatch menu bar icon to see each task’s name and time on one line when they
fit. A subtle mint highlight and a Pause button mark the running row. The others show Play.
**New Task**, **Show Clock** and **Quit** stay available. Opening or dismissing the menu
leaves tracking alone.

## Switching and returning

Choose a different task to pause the previous one and start the chosen one immediately.
At most one task is selected. A switch resets Session to zero and restores the chosen task’s
own time without a confirmation or timed break.

![Switch from Writing to Reading and back, starting each new session at zero][switches]

| Action | Session | Task total | Writing | Reading |
| --- | ---: | ---: | ---: | ---: |
| Work on Writing for 10 minutes | 10 min | 10 min | 10 min | 0 min |
| Select Reading | 0 min | 0 min | 10 min | 0 min |
| Read for 5 minutes | 5 min | 5 min | 10 min | 5 min |
| Return to Writing | 0 min | 10 min | 10 min | 5 min |
| Write for 3 more minutes | 3 min | 13 min | 13 min | 5 min |

## Pause and Break

![Break measures time away while Pause holds the same work readings without a break timer][pauses]

Both choices freeze Writing at a 3-minute session and a 13-minute task total. Only **Break**
shows a bubble counting time away. Choosing Reading from either state starts a new session
at zero with 5 minutes already on Reading.

## Details in the original app

- With no selection, Play adds **Untitled** to the list and starts it. You can return to it.
  **New Task** accepts a unique, nonblank name. **Start** adds the task and starts timing it.
- Selecting the running task’s name leaves the session alone. Its Pause button opens the
  same Break or Pause choice as the widget. Timing continues until a choice is made.
  Back keeps the current session. Play after a pause or break starts a new one.
- Long names shorten in the middle so similar names retain their distinguishing endings.
  A menu row can wrap to two lines. Hovering reveals the full name.
- All tasks and times live in memory. Relaunching starts with an empty list and zero readings.
  The Show Clock preference survives a relaunch.

The [Klokki Slim study](klokki-slim.md) and [Mac timer comparison](macos-timer-comparison.md)
informed the menu design. The [app history](../CHANGELOG.md#task-switching) shows the result.

[issue]: https://github.com/verrchu/stopwatch/issues/69
[build]: https://github.com/verrchu/stopwatch/issues/71
[clock]: https://github.com/verrchu/stopwatch/issues/84
[first]: ../CHANGELOG.md#create-task-on-the-timer
[list]: ../CHANGELOG.md#control-tasks-without-closing-the-list
[picker]: ../CHANGELOG.md#choose-a-break-duration
[progress]: ../CHANGELOG.md#elapsed-and-allotted-break-time
[breaks]: ../README.md#start-take-a-break-or-pause
[controls]: ../README.md#start-or-switch-tasks
[time]: ../README.md#local-time
[layout]: https://github.com/verrchu/stopwatch/issues/69#issuecomment-8074999284
[readings]: https://github.com/verrchu/stopwatch/issues/69#issuecomment-8075026836
[tasks]: images/issue-69-tasks.png
[switches]: images/issue-69-switching.png
[pauses]: images/issue-69-pauses.png
