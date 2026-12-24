# Matching the timer to macOS Control Center

**23 December 2026.** We tested the [original capsule](../CHANGELOG.md#floating-capsule).
The measurements below apply to that design. See the [README](../README.md) for current
controls and the [app history](../CHANGELOG.md) for changes to the glass and layout.

**Use option 2 for [issue #10][rollout].** Set `hasShadow = false` in `TimerPanel` and keep the
regular SwiftUI glass capsule, button and panel size. The owner accepted either 2 or 3. Option 3
added little visible benefit and enlarged the window around the controls.

This removes a separate window shadow. It leaves the material’s dark edge and matte appearance
largely intact in our capture. None of the tested treatments reproduced Control Center’s curved,
water-drop highlights. White digits still have low contrast over a bright document.

## What to match

Open [Control Center on a Mac][guide] over wallpaper with a bright diagonal. Start with
[Apple’s macOS 27 image][mac27].

- **Panel.** Wallpaper shows through the gaps between controls. Each tile has its own edge. Use
  one tile as the reference for the entire timer.
- **Capsule.** Follow the diagonal through the right end of AirDrop. The band softens and bends,
  yet its color and direction survive. On Focus, bright top and bottom highlights give way to
  darker sides. The small “FaceTime recently” capsule shows the effect at a smaller scale.
- **Controls.** Compare Bluetooth On (white disc, blue symbol) with the translucent disc behind
  the moon in Focus. The selected state stands out inside a translucent tile. Keep the timer’s
  action distinct from its surrounding glass.

In [the Tahoe 26 preview][mac26], the Focus capsule picks up green while the Sound tile below it
picks up deep blue. These images show different wallpapers and OS versions. They illustrate the
target appearance without identifying the material Apple uses for any given tile.

**Volume and brightness HUD.** Use the compact overlay that appears when pressing a keyboard
volume or brightness key with Control Center closed. In [MacStories’ Tahoe review][hud-review],
the [volume screenshot][hud-image] shows a narrow highlight curving around the top left and
bottom right. A dark item behind the speaker label blurs through the center, while the label
and slider stay sharp.

In [MacRumors’ macOS 27.2 beta report][hud-beta], open the [full-size screenshot][hud-full].
The toolbar line bows near the capsule ends. A thin red highlight runs along the *top* rim while
the red banner sits *below* the indicator. Compare these details on the installed OS. The beta
image alone can’t establish the appearance on 27.3.1.

## Native comparison on macOS 27.3.1

![Seven native timer variants on color, light and dark backgrounds](images/native-comparison.png)

On 23 December 2026 we ran a temporary accessory app with 21 nonactivating panels over one
separate window of synthetic backgrounds. Each 304 × 45 pt capsule showed `00:00:00.000` and
Start. The app was inactive in Dark Aqua at 2×. Reduce Transparency and Increase Contrast were
off. We didn’t record the Liquid Glass slider or Show Borders setting. ScreenCaptureKit captured
only the app’s 22 windows.

- **01–03.** Row 01 used the Step 1 panel. Turning off its window shadow (02) made little
  visible difference. Giving the glass eight points of transparent space on every side (03)
  left the dark edge. Subsequent rows kept the extra space with the window shadow disabled.
- **04–06.** SwiftUI clear (04) revealed more of the color bands and lost contrast on the light
  document. AppKit regular (05) and clear (06) closely resembled their SwiftUI counterparts
  (03 and 04). Neither switch reproduced the bright directional rim in Control Center.
- **07.** Explicitly white digits on clear glass with a 35% black capsule behind it improved
  contrast on the document but dulled the colors and darkened the whole tile elsewhere.

**Contrast spot check.** On the light document, the digits measured about 2.2–2.3:1 in rows
01–03, 1.9–2.1:1 in row 04 and 3.8–4.1:1 in row 07. To repeat, convert the original PNG to
sRGB. At y = 299 px from the top, then every 156 px, compare the middle of each zero’s left
stroke with the center of the same zero using the [relative luminance contrast ratio][ratio].
The first pair is at x = 1165 and 1175 px. These samples cover nine digits on one background.

In a second run on the same Mac, placing clear AppKit glass directly at the window root, enabling
interactive glass in either framework, grouping glass or forcing light or dark panel appearance
also failed to restore the bright curved highlights at rest.

**Limits.** The same process owned the backdrop and panels. A filtered capture may omit window
shadows or differ from the desktop as seen over other apps. It can’t rule out a shadow contribution
there. The comparison used static panels with mouse events disabled.

## Why the timer can look different

In Step 1, [TimerView][view] applies `.glassEffect(.regular, in: .capsule)` after padding the
time and its prominent accent button. There’s no custom outer stroke, clip or blur.
[TimerPanel][panel] puts the hosting view in a clear, nonopaque, borderless `NSPanel` sized to
`fittingSize`, with [`hasShadow`][shadow] on.

**Edge.** A window that ends exactly at the capsule can cut off effects beyond it. Row 03 tested
this by adding transparent space *after* the glass. The edge persisted. Apple describes
[adaptive shadows at WWDC25, 11:38][shadows] and [stronger diffusion, darker edges and brighter
highlights at WWDC26, 22:43][changes]. Some darkening along the curve is expected on macOS 27.

**Matte center.** [Regular glass][materials] softens detail and adapts brightness to keep labels
legible. The timer can sit on white documents, dark editors or tiny moving text. [Clear glass][clear]
preserves more detail but puts the burden of contrast on us. For bright media, Apple suggests
placing a dark layer at 35% opacity behind clear glass. Use that as a starting point for a test
with bright text. It doesn’t guarantee legibility over another app.

**Focus.** Apple shows [glass receding when a Mac window loses focus at 12:37][focus].
The timer can’t become key. Its [`appearsActive`][active] override asks SwiftUI views to look
active. It does not activate the window or promise a particular glass rendering. Keep typing focus
in the underlying app.

## How other Mac overlays do it

- **[Photonz][photonz]** displays elapsed time and a prominent Stop button in a
  [regular SwiftUI capsule][photonz-view]. Its nonactivating panel has no window shadow. It leaves
  six points outside the glass, a useful test for clipping.
- **[Thaw][thaw]** embeds a SwiftUI hosting view in an AppKit glass view. Its
  [panel setup][thaw-shadow] explicitly disables the window shadow after observing a black outline
  and transient square corners. Its menu can become key, which can affect the comparison.
- **[Snapzy][snapzy]** uses a tinted clear capsule with local darkening, light text, a custom rim
  and a more opaque fallback for Reduce Transparency. It also manages a [second window][snapzy-shadow]
  for the shadow. Each extra layer complicates contrast, edge alignment or input handling.

These are source comparisons. A [brightness overlay developer][hud] also reported a flat SwiftUI
panel and better results with AppKit on early macOS 27 betas. The final effect relied on private
filters. Avoid those undocumented dependencies. Check how each public API responds when content
in another app moves behind the timer.

Rows 05 and 06 replaced the SwiftUI glass with one [`NSGlassEffectView`][appkit] at a 22.5 pt
radius, half the capsule height. We put the hosting view in [`contentView`][content],
as [Apple recommends at 18:13][appkit-session]. The explicit [`.behindWindow`][behind] blending
mode belongs to `NSVisualEffectView`, a different material. [SwiftUI’s glass container][swiftui]
groups nearby glass shapes. A single capsule needs no group or [second glass layer][layers].

## Repeat the visual check

1. Record OS version, display scale, light or dark appearance and the Liquid Glass setting
   ([Clear or Tinted from Tahoe 26.1][appearance26], [slider on macOS 27][appearance27]).
   The system preference and the developer’s `Glass.clear` choice are independent inputs.
2. Freeze the same time and label at the same screen coordinates. Compare one change at a time
   over a white document, dark editor, colorful diagonal and scrolling text. Inspect at normal
   size first. [Press Shift-Command-4 and drag][capture] to include the background and space
   around the edge. A window-only capture can omit the desktop, and Option-click in window
   capture mode explicitly omits the window shadow.
3. For option 2, compare the edge, position and legibility against rows 01 and 02. Look for
   clipped shadows, a continuous black line or weaker digits, punctuation and button labels.
   For a closer match to Control Center, look for the diagonal bending through the capsule
   and highlights that vary around the rim.
4. Repeat with [Reduce Transparency and Increase Contrast][accessibility], then
   [Show Borders][borders] on macOS 27. Stronger edges and more opaque fills can be intentional.
   Check for unwanted motion with Reduce Motion enabled.
5. Start, stop and resume while another app has focus. Verify first-click response, continued
   typing in that app, the quit menu and the [Spaces round trip][spaces]. If adding outer padding,
   preserve the visible 16-point inset and check clicks just outside the capsule.

[rollout]: https://github.com/verrchu/time-tracker-macos/issues/10
[guide]: https://support.apple.com/en-euro/guide/mac-help/mchl50f94f8f/27/mac/27
[mac27]: https://ipcdn-web.apple.com/assets/v2/web/d12db0a5-2451-4a5c-a90e-ce558e67a172
[mac26]: https://www.apple.com/newsroom/images/2025/06/macos-tahoe-26-makes-the-mac-more-capable-productive-and-intelligent-than-ever/article/Apple-WWDC25-macOS-Tahoe-26-Control-Center-250609_big.jpg.large.jpg
[hud-review]: https://www.macstories.net/stories/macos-26-tahoe-the-macstories-review/3/
[hud-image]: https://cdn.macstories.net/untitled-19-1757706948072.png
[hud-beta]: https://www.macrumors.com/2026/09/21/macos-27-2-slider-design/
[hud-full]: https://images.macrumors.com/article-new/2026/09/macos-27-2-new-sliders.jpg
[ratio]: https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio
[view]: https://github.com/verrchu/time-tracker-macos/blob/b89bd2a93c47ddcbe87cf376262fe8893363a03a/Sources/TimeTracker/TimerView.swift#L17-L49
[panel]: https://github.com/verrchu/time-tracker-macos/blob/b89bd2a93c47ddcbe87cf376262fe8893363a03a/Sources/TimeTracker/TimerPanel.swift#L7-L33
[shadow]: https://developer.apple.com/documentation/appkit/nswindow/hasshadow
[shadows]: https://developer.apple.com/videos/play/wwdc2025/219/?time=698
[changes]: https://developer.apple.com/videos/play/wwdc2026/102/?time=1363
[materials]: https://developer.apple.com/design/human-interface-guidelines/materials
[clear]: https://developer.apple.com/documentation/swiftui/glass/clear
[focus]: https://developer.apple.com/videos/play/wwdc2025/219/?time=757
[active]: https://developer.apple.com/documentation/swiftui/environmentvalues/appearsactive
[photonz]: https://github.com/dzearing/photonz/blob/3a1138214405054f6352de1b5d28e771645da76c/Sources/Photonz/Capture/RecordingControlsController.swift#L87-L114
[photonz-view]: https://github.com/dzearing/photonz/blob/3a1138214405054f6352de1b5d28e771645da76c/Sources/Photonz/Capture/RecordingControlsController.swift#L234-L274
[thaw]: https://github.com/thaw-app/Thaw/blob/7d8279d882af995e90e6f93632552e6db7730b3e/packages/ThawExtras/Sources/ThawExtraHelper/Panel/ControlCenterPanel.swift#L44-L58
[thaw-shadow]: https://github.com/thaw-app/Thaw/blob/7d8279d882af995e90e6f93632552e6db7730b3e/packages/ThawExtras/Sources/ThawExtraHelper/Panel/ControlCenterPanel.swift#L88-L103
[snapzy]: https://github.com/duongductrong/Snapzy/blob/9c3b0497b48b9bbd681ee17d18c173448690e508/Snapzy/Features/Automations/Engine/AutomationRunHUD.swift#L259-L323
[snapzy-shadow]: https://github.com/duongductrong/Snapzy/blob/9c3b0497b48b9bbd681ee17d18c173448690e508/Snapzy/Features/Automations/Engine/AutomationRunHUD.swift#L165-L195
[hud]: https://habr.com/en/articles/1053570/
[appkit]: https://developer.apple.com/documentation/appkit/nsglasseffectview
[content]: https://developer.apple.com/documentation/appkit/nsglasseffectview/contentview
[appkit-session]: https://developer.apple.com/videos/play/wwdc2025/310/?time=1093
[behind]: https://developer.apple.com/documentation/appkit/nsvisualeffectview/blendingmode-swift.enum/behindwindow
[swiftui]: https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views
[layers]: https://developer.apple.com/videos/play/wwdc2025/219/?time=804
[appearance26]: https://support.apple.com/en-us/122868
[appearance27]: https://support.apple.com/en-euro/guide/mac-help/mchlp1225/27/mac/27
[capture]: https://support.apple.com/en-us/102646
[accessibility]: https://support.apple.com/en-euro/guide/mac-help/unac089/27/mac/27
[borders]: https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityshowborders
[spaces]: ../README.md#example-workflow
