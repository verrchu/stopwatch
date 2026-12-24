# Installing and sharing Stopwatch outside the Mac App Store

**24 December 2026.** This note describes copying a local build in Finder. See the
[README](../README.md#run-the-timer) for the current `./install.sh` instructions.

For future downloads, attach a ZIP containing a signed, notarized app to a GitHub Release.
The release process below is a recommendation only.

## Local builds

[`run.sh`](../run.sh) calls [`build.sh`](../build.sh) and opens `dist/Stopwatch.app`. The app
runs independently of the repository. Copy it to `~/Applications` on the build Mac without a
paid developer account. Rebuilding updates only the copy in `dist`.

The build uses an ad hoc signature and targets the build architecture by default.
[macOS 26+](../Package.swift) is the OS requirement. A build for Apple silicon alone won’t
run on Intel. The ad hoc signature provides no verified publisher identity, so [Gatekeeper][id]
can block a downloaded copy. Uploading it to GitHub wouldn’t change that.

## Why a GitHub Release and a ZIP?

- A [GitHub Release][release] ties download files and release notes to a Git tag. Attach the
  built app separately. GitHub’s automatic source archives omit the built app.
- [Actions artifacts][artifacts] suit temporary test builds. Downloads require sign-in and
  repository read access, and artifacts expire after 90 days by default.
- A [ZIP][packaging] is simple for one app. Unzip it and copy the app to Applications. A disk
  image (DMG) can itself be signed and present a drag-to-Applications shortcut, but adds steps
  to build, mount and eject it. With a ZIP, the app inside carries the signature.

## Proposed first release

1. Build and test manually from a clean checkout of the exact reviewed commit. Keep the bundle
   ID stable. [Info.plist](../Info.plist) currently says 0.1.0, build 1. Match the version to
   the tag (e.g. `v0.1.0`) and increment the build number for each new build. Label the download
   with the tested minimum macOS version and the requirement for an Apple M-series Mac.
   The [product scope](../GUIDELINES.md#product-scope) rules out Intel builds.
2. Follow the [privacy checks](../GUIDELINES.md#treat-all-project-activity-as-public) before any
   upload. Even a release executable can contain local paths. Strip debug symbols from a staged
   copy before signing and recheck the binary, metadata and archive. Confirm the signing identity
   is suitable for public display. Keep private keys and credentials out of Git and logs.
3. The [Apple Developer Program][program] normally costs US$99 per year or the local equivalent.
   Sign the app with [Developer ID Application][id], [Hardened Runtime and a secure timestamp][sign].
   [Submit a ZIP to Apple][notary] with `notarytool`. After acceptance, staple the ticket to the
   app and make a fresh ZIP containing that app.
4. Unpack the final ZIP. Verify the signature with `codesign`, validate the ticket with
   `stapler` and test Gatekeeper by downloading the ZIP in a browser on a clean Mac. Unzip,
   copy and open the app with default security settings before publishing the release.

For updates, download the next release, unzip it, quit Stopwatch, replace the app and reopen it.
Quitting clears all timer readings. There’s no automatic updater.

[release]: https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases
[artifacts]: https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts
[packaging]: https://developer.apple.com/documentation/xcode/packaging-mac-software-for-distribution
[program]: https://developer.apple.com/programs/whats-included/
[id]: https://developer.apple.com/help/account/certificates/create-developer-id-certificates
[sign]: https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution
[notary]: https://developer.apple.com/documentation/security/customizing-the-notarization-workflow
