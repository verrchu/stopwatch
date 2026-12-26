# Matching the macOS volume bubble

**24 December 2026 · [Issue #37][issue].** The owner [chose C3][decision] for the main
timer in both Light Mode and Dark Mode. Keep the overlay in Dark Aqua with regular glass,
white text, a thin inner highlight and no extra black backing.
The [comparison](#comparing-c-in-light-mode) shows the trade-off on bright windows.
C3 measured 2.95:1 on a white document, below the targets for digits and labels.
We used the [two-reading Stopwatch][watch] as our baseline. [Issue #41][implementation]
applied [the same glass](../CHANGELOG.md#dark-glass) to the main timer and break bubble.
The samples predate the [current playback controls](../README.md#start-take-a-break-or-pause).

## What BetterDisplay actually draws

The [developer confirms][author] that BetterDisplay recreated the Tahoe on-screen display
(OSD) and [keeps the current app source private][private]. The [default branch][repo] has
only a README. We checked the MIT-licensed `opensource` branch. It contains
[BetterDummy from 2022][dummy], years before Liquid Glass. The [license terms][terms] cover
free and Pro use, and the [OSD controls][license] are available without Pro. We found no
published source for the modern glass renderer.

- **macOS 26.** BetterDisplay offered both a system option and its own overlay. The developer
  [describes AppKit limitations][appkit-notes] and workarounds to approximate Control Center
  glass. Code later shared with MonitorControl restored the [legacy indicator][legacy].
- **macOS 27.** The developer [reports removing][removed] an alternative way to invoke the
  system indicator in BetterDisplay 5.0.6 after it broke on macOS 27.2. The
  [5.1.1 release notes][release] document a rounded, segmented design enabled by default
  on macOS 27.2. The author later described the look as the [“exact Apple recipe”][recipe]
  without identifying the classes, layers or parameters.
- **This Mac.** We checked the installed version, [BetterDisplay 5.4.2][installed] on macOS 27.3.1.
  The [guide][guide] says a saved *System OSD* choice now falls back to the app-drawn
  *Under the app menu icon*. *Traditional OSD* and the system-rendered *Live Activity* on
  27.3+ are separate options. For ordinary app-drawn feedback, [background adaptation][prefs]
  defaults on and the extra shadow defaults off. We didn’t inspect the owner’s preferences.

## What to look for

- **[macOS 27.2 beta volume][volume].** In [MacRumors’ image][volume-image], follow the
  toolbar divider through the capsule. It bows near both ends. The red strip below the bubble
  echoes along the upper rim. Toolbar icons remain visible, softened behind the sharp speaker
  and meter. This is a useful target for transmitted color and distortion on a busy backdrop.
- **[Tahoe volume][tahoe].** In [MacStories’ image][tahoe-image], the rim brightens around
  the upper left and lower right. The dark object behind the speaker name blurs into the blue.
- **[BetterDisplay brightness][examples].** The [rounded example][rounded] has a bright upper
  and lower rim that fades at the sides, with dark symbols on a light center. The
  [hover example][hover] uses a different shape. The smooth backdrop in both images gives
  little evidence about how either would bend a sharp line.

These screenshots use different backgrounds, styles and versions. They show visual cues.
They cannot establish an identical rendering method or how the current Mac looks in motion.

## What the public APIs give us

The baseline [TimerView][view] put white text on a black capsule at 50% opacity in light mode
and 33% in dark mode, then applied regular [SwiftUI glass][swiftui]. This backing can mute
color across the surface. [TimerPanel][panel] is transparent, shadowless and nonactivating. Apple
shows [glass receding as a window loses focus][focus]. Setting [`appearsActive`][active]
guides SwiftUI styling without making our panel key or guaranteeing the system indicator’s rim.

The [Control Center study][previous] tested a smaller 304 × 45 pt timer. Removing the window
shadow, adding transparent padding and switching to AppKit all left the dark edge. Clear glass
passed more color but made text harder to read over white. [Apple recommends][clear] dimming
behind clear glass for legibility. The earlier measurements don’t cover today’s two readings.

Three open-source overlays illustrate the trade-offs. We inspected source only.

- TrackpadEdge’s [compact variant][track] uses a regular SwiftUI capsule around an icon, bar
  and number. Its [panel][track-panel] ignores clicks. Stopwatch needs its own event handling.
- SlideSense uses an untinted [`NSGlassEffectView`][appkit] on macOS 26+ with Swift 6.2+,
  puts its [content inside the glass][slide] and resolves [label color][slide-color]
  against the background view’s appearance. C1 tests this idea in SwiftUI.
- volumeHUD’s [non-key panel][volumehud] relies on a private window hook for active appearance.
  Keep keyboard focus in the underlying app and avoid undocumented overrides.

## Comparison on macOS 27.3.1

![Rows A–E of the paused timer over color bands, a light document and a dark editor][comparison]

All three columns use Dark Aqua. See the [light document in Aqua][aqua] for light mode.
The ratios below compare white text to its immediate background on the light document.

| Row | SwiftUI glass | Black backing | Added rim | Dark Aqua | Aqua |
| --- | --- | --- | --- | ---: | ---: |
| A · Baseline | Regular | 33% dark, 50% light | No | 5.82:1 | 4.47:1 |
| B | Regular | 33% dark, 50% light | Yes | 5.82:1 | 4.47:1 |
| C | Regular | None | Yes | 2.95:1 | 1.16:1 |
| D | Clear | 35% | No | 3.74:1 | 2.74:1 |
| E | Clear | 35% | Yes | 3.74:1 | 2.74:1 |

**Compare A with B and D with E for the rim.** We added a 1 pt white [inner stroke][stroke] after
the glass, with opacity at 82%, 13%, 2.5%, 9% and 70% in even steps from top to bottom.
The highlight fades at the sides. It stands out most over the dark editor. The diagonal bands
soften inside the glass, but none of the five treatments shows the pronounced bending and
colored reflection in the macOS 27.2 reference.

**Compare B with C for the backing.** B was our first recommendation because its rim preserved
A’s text contrast. The black backing dulled the colors and the Aqua labels still fell just
short of 4.5:1. Removing that backing in C brings back more color and washes out the white
text in Aqua. D and E lose contrast on the light document too. Both the material and backing
differ from A.

**Capture.** At 2×, an inactive test app staged one column at a time. Each used five non-key
470 × 82 pt panels over one synthetic background window. Row A used the [baseline panel][panel]
with test placement, level and mouse handling. B–E used matching nonactivating test panels.
ScreenCaptureKit included only those six windows and excluded shadows. Reduce Transparency
and Increase Contrast were off. Other system glass and accessibility settings were unrecorded.
These static, same-app captures cannot establish behavior over another app or during a drag.

**Spot checks.** Use Core Graphics to draw each original PNG into an 8-bit sRGB bitmap, then
compare [relative luminance][ratio]. Count pixels from the top left, starting at zero. In A,
compare the first Session zero’s left stroke and center at x = 1296 and 1314, y = 204.
For the label’s “i”, use x = 1467 and 1470, y = 140. Add 232 to y per row. In the Aqua
image subtract 1056 from x. The two samples agree within each row and appearance.

## Comparing C in Light Mode

The owner [preferred C][feedback] in the first comparison except in Light Mode, where the
white text washed out. We tested changes to the text color, the backing and the panel appearance.

![C, C1, C2 and C3 in Light Mode over a white document, color bands and a dark editor][c-light]

We kept C’s regular glass, 1 pt rim and paused readings. Each column used the same setup as
above with four test panels. In Light Mode, the first three panels used Aqua. C3 forced Dark
Aqua. The table shows text contrast on the white document.

| Row | Change from C | Contrast |
| --- | --- | ---: |
| C | White text without a black backing | 1.16:1 |
| C1 | [`Color.primary`][primary] for both readings, labels and the 24% divider | 18.12:1 |
| C2 | White text with 52% black backing in Light Mode only | 4.81:1 |
| **C3 · Selected** | White text with the panel always in Dark Aqua | 2.95:1 |

**C3 keeps the same appearance.** In the Dark Mode pass all four treatments looked like C.
C3 preserved that appearance in Light Mode too. Its white text measured 14.18:1 over the
dark editor. Over the bands the digit measured 4.55:1 and the label 6.31:1. On the white
document both measured 2.95:1 in each mode. The static rim still lacks the volume bubble’s
changing reflections.

**Alternatives.** C1 gave the strongest contrast on the white document in Light Mode. Its
text turned black in Aqua and the color bands stayed visible. Over the bands we measured
11.08:1 for the digit and 9.30:1 for the label. Over the dark editor both measured 6.46:1.
C2 also cleared the text targets in these Light Mode samples, but darkened the whole capsule.
In Dark Mode all four scored 2.95:1 on white.

**Future contrast test.** To improve C3 over bright windows, try a soft shadow or localized
dimming behind the text. Measure both readings and labels again, checking whether the rim
and bands retain their color. These adjustments were outside the tested C3 design.

**Repeat the checks.** Use the same sRGB method as above. In the first row of the white
column, compare x = 240 and 258 at y = 204 for the digit and x = 411 and 414 at y = 140
for the label. Add 232 to y per row and 1056 to x per column.

## How to verify a candidate

1. Hold the 470 × 82 pt frame, 40 pt digits, 14 pt labels and state symbol constant. At the
   same coordinates, compare the current timer with one change at a time over white, a dark
   editor and a saturated diagonal. Add a thin line and move it behind each end. Distinguish
   real displacement from a fixed highlight. Check that the time stays readable as text scrolls.
2. Check [text contrast][contrast] against the adjacent background. Aim for at least 4.5:1 on
   the 14 pt labels and 3:1 on the 40 pt digits. Spot checks can reveal problems but cannot
   establish legibility over every app.
3. Record the OS, display scale, appearance, system Liquid Glass preference and focus state.
   Repeat in light and dark mode, with Reduce Transparency, Increase Contrast, Reduce Motion
   and, on macOS 27, [Show Borders][borders]. Respect stronger edges and opaque fills.
4. Test the [current controls](../README.md#start-take-a-break-or-pause), including Back,
   Break and Pause. Check the first click while typing in another app, the context menu and
   the accessible buttons. Drag each display’s copy independently. Check both readings stay
   in sync, then change Spaces and return. [Disable hit testing][hits] on the decorative rim.

BetterDisplay documents a [display-only volume preview][preview] for future comparisons.
We used published references and left volume, brightness and display settings unchanged.

[issue]: https://github.com/verrchu/stopwatch/issues/37
[feedback]: https://github.com/verrchu/stopwatch/pull/40#issuecomment-8031256662
[decision]: https://github.com/verrchu/stopwatch/pull/40#issuecomment-8031371300
[implementation]: https://github.com/verrchu/stopwatch/issues/41
[watch]: ../CHANGELOG.md#stopwatch
[author]: https://github.com/MonitorControl/MonitorControl/issues/1778#issuecomment-3538475972
[private]: https://github.com/waydabber/BetterDisplay/discussions/4837#discussioncomment-14980598
[repo]: https://github.com/waydabber/BetterDisplay/tree/71532670bd8ee7c8ebbbd3d5f3374a03741cd9f1
[dummy]: https://github.com/waydabber/BetterDisplay/tree/0aa8394a3c04762d41268fa9c35053ef24d1ef1e
[terms]: https://betterdisplay.pro/guide/licensing/terms/
[license]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/#features-requiring-pro-license
[appkit-notes]: https://github.com/waydabber/BetterDisplay/discussions/5075#discussioncomment-15704053
[legacy]: https://github.com/MonitorControl/MonitorControl/issues/1778#issuecomment-5676683237
[removed]: https://github.com/waydabber/BetterDisplay/issues/5619#issuecomment-5831899045
[release]: https://github.com/waydabber/BetterDisplay/releases/tag/v5.1.1
[recipe]: https://github.com/MonitorControl/MonitorControl/issues/1904#issuecomment-6054724463
[installed]: https://github.com/waydabber/BetterDisplay/releases/tag/v5.4.2
[guide]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/#location-and-style
[prefs]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/#appearance-and-values
[volume]: https://www.macrumors.com/2026/09/21/macos-27-2-slider-design/
[volume-image]: https://images.macrumors.com/article-new/2026/09/macos-27-2-new-sliders.jpg
[tahoe]: https://www.macstories.net/stories/macos-26-tahoe-the-macstories-review/3/
[tahoe-image]: https://cdn.macstories.net/untitled-19-1757706948072.png
[examples]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/#interacting-with-feedback
[rounded]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/assets/keyboard-osd-interaction-rounded-light.webp
[hover]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/assets/keyboard-osd-interaction-light.webp
[view]: https://github.com/verrchu/stopwatch/blob/737f7337abe41df09581f59cd931564f1a5f6705/Sources/Stopwatch/TimerView.swift#L28-L85
[panel]: https://github.com/verrchu/stopwatch/blob/737f7337abe41df09581f59cd931564f1a5f6705/Sources/Stopwatch/TimerPanel.swift#L46-L87
[swiftui]: https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views
[focus]: https://developer.apple.com/videos/play/wwdc2025/219/?time=757
[active]: https://developer.apple.com/documentation/swiftui/environmentvalues/appearsactive
[previous]: control-center-glass.md#native-comparison-on-macos-2731
[clear]: https://developer.apple.com/documentation/swiftui/glass/clear
[track]: https://github.com/IslamovMukhammad/TrackpadEdge/blob/d9110c300335592a29461e7a3c03257f6a8f2639/Sources/TrackpadEdge/HUD/HUDVariants.swift#L295-L312
[track-panel]: https://github.com/IslamovMukhammad/TrackpadEdge/blob/d9110c300335592a29461e7a3c03257f6a8f2639/Sources/TrackpadEdge/HUD/HUDController.swift#L181-L198
[appkit]: https://developer.apple.com/documentation/appkit/nsglasseffectview
[slide]: https://github.com/shashvat1965/slidesense/blob/d12461f907f4c3966f585b0dcf04ba751b8aa27b/Sources/SlideSenseCore/UI/HUDView.swift#L108-L151
[slide-color]: https://github.com/shashvat1965/slidesense/blob/d12461f907f4c3966f585b0dcf04ba751b8aa27b/Sources/SlideSenseCore/UI/HUDView.swift#L370-L397
[volumehud]: https://github.com/dannystewart/volumeHUD/blob/8d8adadf022d73eec3216824bba4daab37439249/volumeHUD/UI/ModernHUD.swift#L32-L45
[comparison]: images/volume-comparison.png
[aqua]: images/volume-comparison-aqua.png
[stroke]: https://developer.apple.com/documentation/swiftui/insettableshape/strokeborder(_:linewidth:antialiased:)
[ratio]: https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio
[c-light]: images/volume-c-light.png
[primary]: https://developer.apple.com/documentation/swiftui/color/primary
[contrast]: https://developer.apple.com/design/human-interface-guidelines/accessibility
[borders]: https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityshowborders
[hits]: https://developer.apple.com/documentation/swiftui/view/allowshittesting(_:)
[preview]: https://betterdisplay.pro/guide/interface-reference/settings/keyboard/osd/#show-feedback-from-a-script
