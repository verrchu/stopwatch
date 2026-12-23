# Time tracker for macOS

**Status** — Gathering requirements. No implementation yet.

I want to keep track of my time without leaving the app or desktop where I’m working.

## Confirmed requirements

- I can track time on macOS and see it in an overlay.
- The overlay stays visible above other apps, even when I switch apps or bring another window to
  the front.
- The overlay follows the active macOS desktop (Space) automatically. I don’t have to reopen it on
  each desktop.

## Example workflow

Start with the overlay visible on Desktop 1 while tracking time.

1. Switch from a text editor to a browser whose window covers the same area. The overlay stays
   visible above the browser.
2. Switch to Desktop 2. The overlay appears there automatically and continues showing the same
   tracking session.
3. Switch back to Desktop 1. The overlay is still visible and the tracked time hasn’t reset.

## First milestone

[Step 1](https://github.com/verrchu/time-tracker-macos/issues/4) is a top-right Liquid Glass
timer showing `HH:MM:SS.mmm`. One button changes from Start to Stop to Resume. Stopping freezes
the displayed time. Resuming continues from that value.

## Open questions

Beyond Step 1, these product choices remain open.

- **Drawing the overlay** — Should I drag to define its size and position, move a ready-made
  timer, or draw freely on the screen?
- **Tracking time** — What starts and stops tracking? Should I be able to assign time to a task or
  project?
- **Display** — What should the overlay show while tracking is active or idle?
- **Interaction** — Should the overlay have timer controls, let clicks pass through to the app
  underneath, or support both?
- **Full-screen apps** — How should the overlay behave when an app enters or leaves full screen?
- **Multiple displays** — Should the overlay appear on every display or follow the display
  I’m using?

## Development

We chose Swift for time tracking, SwiftUI for native Liquid Glass controls and AppKit for the
floating panel across Spaces. See [the technology decision](research/macos-stack.md) for
alternatives, macOS support and parallel development.

The project owner directs the product. AI agents turn specifications, feature requests and bug
reports into GitHub issues, reviewed pull requests and merged changes. See the
[development guidelines](GUIDELINES.md) for the workflow.
