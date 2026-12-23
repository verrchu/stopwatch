#!/bin/sh
set -eu
cd "$(dirname "$0")"

swift build --configuration release --product TimeTracker
bin_dir=$(swift build --configuration release --show-bin-path)
app="dist/Time Tracker.app"
executable="$app/Contents/MacOS/TimeTracker"
if [ -x "$executable" ] && [ "$executable" -nt "$bin_dir/TimeTracker" ] &&
    cmp -s Info.plist "$app/Contents/Info.plist" && codesign --verify --strict "$app"; then
    printf 'Up to date: %s\n' "$app"
    exit 0
fi

mkdir -p "$app/Contents/MacOS"
install -m 644 Info.plist "$app/Contents/Info.plist"
install -m 755 "$bin_dir/TimeTracker" "$executable"
codesign --force --sign - "$app"
printf 'Built %s\n' "$app"
