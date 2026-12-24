# Fewer Computer Use prompts on macOS

24 December 2026 · [Issue #25][issue]

**Batch desktop checks on one Stopwatch build.** Builds, tests and reviews can run in
parallel from the command line without opening a different app for every check.

## What likely triggered the prompts

Before the [rename](../CHANGELOG.md#stopwatch), the coordinator opened Time Tracker and several
temporary macOS apps to compare designs, capture screenshots and test interactions. Reviewers
and implementers used command-line tools. The coordinator alone could therefore trigger
several [app approvals][apps].

OpenAI describes approval by target app. Its guide does not say that each new subagent triggers
a prompt or specify how a saved approval matches rebuilt Mac apps. We did not record every
prompt. A change of target app is the most likely explanation for at least some of them.

## What the owner can do

- **A prompt names an app.** Use **Allow** for the current request. Choose **Always allow**
  only if you trust ChatGPT to control that app in future tasks. Avoid saving access to
  temporary tools. Review saved choices in the ChatGPT desktop app under
  **Settings → Computer Use → Always-allowed apps**. Remove an app there to revoke the grant.
  Sensitive actions can still prompt. See [OpenAI’s approval guide][apps].
- **The same app keeps prompting.** Check the app name and saved list. If the choice to save is
  missing in a managed workspace, check **Save app approvals** with the administrator. Workspace
  rules can restrict saving. An [app access rule][policy] still leaves the approval step in place.
- **macOS requests Screen Recording or Accessibility.** These [system permissions][settings]
  let ChatGPT see and operate the desktop. Review them in **System Settings → Privacy & Security**.
- **A prompt names a command or file.** The task’s [sandbox controls][apps] apply separately.
  Keep those controls in place.

## How to work away from the screen

1. Run `swift test`, [`./build.sh`][build] and Git or GitHub checks in each assigned worktree.
   The build script builds without launching the app. [`./run.sh`][run] opens it.
2. Give the coordinator the app path, code commit and remaining native checks. Group these
   checks on the same build, including any screenshots needed for the history. Check which
   build is running first. Quitting clears the work and break readings.
3. Share evidence with reviewers and identify any checks still outstanding. If a prompt blocks
   the desktop work, continue independent checks while waiting for the owner.

For occasional decisions while away, [a paired phone][remote] can review supported approvals
while the Mac is awake and online. Some prompts may still need local attention. [Locked use][lock]
is a separate opt-in for desktop work while the Mac is locked. It installs an authorization
plug-in and leaves app approvals in place. Routine command-line checks need neither feature.

[issue]: https://github.com/verrchu/stopwatch/issues/25
[apps]: https://learn.chatgpt.com/docs/computer-use#permissions-and-approvals
[policy]: https://learn.chatgpt.com/docs/enterprise/managed-configuration#configure-native-app-access
[settings]: https://learn.chatgpt.com/docs/app/settings#computer-use
[build]: ../build.sh
[run]: ../run.sh
[remote]: https://learn.chatgpt.com/docs/remote-connections
[lock]: https://learn.chatgpt.com/docs/computer-use#locked-use
