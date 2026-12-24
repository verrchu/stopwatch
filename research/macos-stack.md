# Why we chose Swift, SwiftUI and AppKit

**23 December 2026.** This note records the technology choice and the proposed first timer,
including the millisecond display and separate button. See the [README](../README.md) for
current controls and the [app history](../CHANGELOG.md) for later changes.

**Use Swift for tracking and SwiftUI for native Liquid Glass controls.** Host the view in an
AppKit `NSPanel` via [`NSHostingView`][host] to control how it behaves across apps and Spaces.

Swift edits need a rebuild. The compiler checks API availability and we can ship a native app
without a separate interpreter or browser. Reconsider **Python with PyObjC** if rebuilds slow
iteration enough to outweigh SwiftUI and simpler packaging.

## The overlay

SwiftUI’s [`.windowLevel(.floating)`][scene] sets stacking order on macOS 15+. AppKit also lets
us specify how the panel handles deactivation, Spaces and focus.

- **Position.** Inset the [Step 1][first] panel from the top-right of
  [`NSScreen.visibleFrame`][frame] to avoid the menu bar and Dock.
- **Switching apps.** Set [`level = .floating`][level] to stay above normal windows and
  [`hidesOnDeactivate = false`][hide] because panels hide by default when another app activates.
  Higher-level windows can still cover the timer.
- **Switching desktops.** Use [`.canJoinAllSpaces`][spaces] so the same panel can appear on each
  desktop. [`.moveToActiveSpace`][move] only moves the window when it becomes active.
- **Input.** Create the panel with [`.nonactivatingPanel`][activation] and show it with
  [`orderFront(_:)`][order]. A nonactivating panel can still take [keyboard focus][focus].
  Keep [`ignoresMouseEvents`][mouse] off so the single button can receive clicks.
- **Full screen.** [`.canJoinAllApplications`][apps] (macOS 13+) lets eligible overlays join other
  apps’ full-screen Spaces and stay out of Stage Manager layout. [`.fullScreenAuxiliary`][full]
  allows a companion window alongside a full-screen window. Neither guarantees visibility over
  every app.

## Liquid Glass and elapsed time

Target **macOS 26+** initially for native Liquid Glass. Apply SwiftUI’s [`glassEffect`][glass]
once to the floating timer surface. Prefer [regular glass][materials] over clear for unpredictable
backgrounds. Build with a current SDK so [standard controls][adopt] pick up the system appearance.
Use one native button labeled Start, Stop or Resume. Avoid stacking glass effects.

Keep digits legible with system label colors and sufficient contrast. An all-AppKit UI could use
[`NSGlassEffectView`][appglass] if fine control of individual views outweighs declarative layout.
At the time of this study, older OS support was an open question. It would have required
availability checks and an opaque fallback. On 24 December 2026, the
[product scope](../GUIDELINES.md#product-scope) ruled out compatibility work for older macOS
versions.

Accumulate running intervals with a [monotonic clock][clock] independent of the window. Show
`HH:MM:SS.mmm` with [fixed-width digits][digits]. Have [`TimelineView`][timeline] read elapsed
time on each refresh so missed frames don’t affect the result. Showing milliseconds doesn’t
require 1,000 redraws per second.

## Alternatives

- **Python and PyObjC.** Edit and relaunch interpreted Python in [py2app alias mode][py2app].
  [PyObjC wraps AppKit][bridge], including [window behaviors][pywindow] and
  [native glass APIs][pyglass]. SwiftUI is unavailable through this bridge. A standalone release
  bundles Python, bridge modules and dependencies that need testing together.
- **JavaScript or TypeScript and Electron.** [Vite][vite] can hot-reload the web UI.
  [Electron][electron] exposes `setAlwaysOnTop` and `setVisibleOnAllWorkspaces`. A
  [native add-on][addon] can put Liquid Glass behind the HTML. Controls remain web elements,
  and we’d ship and maintain [Chromium and Node.js][process] with the app.
- **TypeScript and Tauri.** [Tauri 2][tauri] supports `alwaysOnTop`, `visibleOnAllWorkspaces`
  and the `liquidGlassRegular` effect for transparent windows on macOS 26+. Tauri uses the
  [system web view][architecture], so it avoids bundling Chromium. The UI can reload, but edits
  to the Rust core still compile. Revisit this option if a shared web UI becomes a priority.

For any stack, plan for [Developer ID signing and notarization][distribution] if we distribute
outside the Mac App Store.

## Iterating in four worktrees

- Keep the timer logic in a Swift package. Run `swift build` and `swift test` in each
  [worktree][slots]. Reuse each package’s own `.build` for [incremental builds][incremental].
  Keep Xcode Derived Data separate too. Limit build concurrency with `--jobs` if needed.
- Worktrees share a desktop. For simultaneous runs use distinct debug bundle IDs to isolate
  [preferences][defaults], separate data directories and a visible slot label. Serialize tests
  that switch desktops or focus. Keep release data out of these runs.

**Local check, 23 December 2026.** On macOS 27.3.1 (Apple silicon), Swift 6.4.4 and SDK 27.3
type-checked the panel and glass APIs targeting macOS 26. Swift Package Manager built a sample
library and ran its Swift Testing test successfully. The selected [Command Line Tools][clt] lack
`xcodebuild`. For a local app, build the executable with Swift Package Manager and package it in
a `.app` bundle. Full Xcode adds Xcode project builds, previews and archives.

## Verify with a running app

Repeat the [desktop round trip][workflow] while running and stopped. Click the button while
typing in another app. Check focus, placement and elapsed time after resuming. Verify VoiceOver
announces the action. Test light and dark windows with Reduce Transparency, Increase Contrast
and Reduce Motion. Explore Stage Manager, full-screen transitions and two displays with separate
Spaces on and off. The [shared timer](../CHANGELOG.md#shared-timer) later added support for
multiple displays. See the README for [open questions][choices] about full-screen apps.

[host]: https://developer.apple.com/documentation/swiftui/nshostingview
[scene]: https://developer.apple.com/documentation/swiftui/scene/windowlevel(_:)
[first]: https://github.com/verrchu/stopwatch/issues/4
[frame]: https://developer.apple.com/documentation/appkit/nsscreen/visibleframe
[level]: https://developer.apple.com/documentation/appkit/nswindow/level-swift.property
[hide]: https://developer.apple.com/documentation/appkit/nswindow/hidesondeactivate
[spaces]: https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct/canjoinallspaces
[move]: https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct/movetoactivespace
[activation]: https://developer.apple.com/documentation/appkit/nswindow/stylemask-swift.struct/nonactivatingpanel
[order]: https://developer.apple.com/documentation/appkit/nswindow/orderfront(_:)
[focus]: https://developer.apple.com/documentation/appkit/nspanel/becomeskeyonlyifneeded
[mouse]: https://developer.apple.com/documentation/appkit/nswindow/ignoresmouseevents
[apps]: https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct/canjoinallapplications
[full]: https://developer.apple.com/documentation/appkit/nswindow/collectionbehavior-swift.struct/fullscreenauxiliary
[glass]: https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)
[materials]: https://developer.apple.com/design/human-interface-guidelines/materials
[adopt]: https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass
[appglass]: https://developer.apple.com/documentation/appkit/nsglasseffectview
[clock]: https://developer.apple.com/documentation/swift/clock
[digits]: https://developer.apple.com/documentation/swiftui/view/monospaceddigit()
[timeline]: https://developer.apple.com/documentation/swiftui/timelineview
[py2app]: https://py2app.readthedocs.io/en/stable/tutorial.html
[bridge]: https://pyobjc.readthedocs.io/en/latest/notes/framework-wrappers.html
[pywindow]: https://github.com/ronaldoussoren/pyobjc/blob/v13.0/pyobjc-framework-Cocoa/PyObjCTest/test_nswindow.py
[pyglass]: https://github.com/ronaldoussoren/pyobjc/blob/v13.0/pyobjc-framework-Cocoa/PyObjCTest/test_nsglasseffectview.py
[vite]: https://www.electronforge.io/config/plugins/vite
[electron]: https://www.electronjs.org/docs/latest/api/browser-window
[addon]: https://github.com/Meridius-Labs/electron-liquid-glass
[process]: https://www.electronjs.org/docs/latest/tutorial/process-model
[tauri]: https://v2.tauri.app/reference/config/#windoweffect
[architecture]: https://v2.tauri.app/concept/architecture/
[distribution]: https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution
[slots]: ../GUIDELINES.md#worktree-pool
[incremental]: https://developer.apple.com/documentation/xcode/improving-the-speed-of-incremental-builds
[defaults]: https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/UserDefaults/AboutPreferenceDomains/AboutPreferenceDomains.html
[clt]: https://developer.apple.com/documentation/xcode/installing-the-command-line-tools
[workflow]: ../README.md#example-workflow
[choices]: ../README.md#open-questions
