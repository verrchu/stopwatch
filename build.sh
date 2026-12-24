#!/bin/sh
set -eu
cd "$(dirname "$0")"

swift build --configuration release --product Stopwatch
bin_dir=$(swift build --configuration release --show-bin-path)
app="dist/Stopwatch.app"
executable="$app/Contents/MacOS/Stopwatch"
icon="$app/Contents/Resources/Stopwatch.icns"
if [ -x "$executable" ] && [ "$executable" -nt "$bin_dir/Stopwatch" ] &&
    cmp -s Info.plist "$app/Contents/Info.plist" && cmp -s Resources/Stopwatch.icns "$icon" &&
    codesign --verify --strict "$app"; then
    printf 'Up to date: %s\n' "$app"
    exit 0
fi

mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
install -m 644 Info.plist "$app/Contents/Info.plist"
install -m 644 Resources/Stopwatch.icns "$icon"
install -m 755 "$bin_dir/Stopwatch" "$executable"
codesign --force --sign - "$app"
# macOS can keep showing the cached icon until the bundle directory changes.
touch "$app"
printf 'Built %s\n' "$app"
