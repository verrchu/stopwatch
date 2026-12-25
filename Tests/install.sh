#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

tmp=$(mktemp -d "${TMPDIR:-/tmp}/Stopwatch test.XXXXXXXX")
export HOME="$tmp/Test Home"
export CFFIXED_USER_HOME="$HOME"
project="$tmp/Stopwatch source"
apps="$HOME/Applications"
app="$apps/Stopwatch.app"
build="$project/dist/Stopwatch.app"
icon=Resources/Stopwatch.icns
pid=''

cleanup() {
    if [ -n "$pid" ]; then kill "$pid" 2>/dev/null || true; fi
    chflags nouchg "$app" 2>/dev/null || true
    rm -rf "$tmp"
}
trap cleanup EXIT

expect_failure() {
    if "$project/install.sh" >"$tmp/log" 2>&1; then
        printf 'Unexpected success during %s\n' "$1" >&2
        exit 1
    fi
    test -z "$(find "$apps" -name '.Stopwatch.*' -print)"
}

mkdir "$HOME" "$project"
cp -R Package.swift Info.plist Resources Sources Tests build.sh install.sh "$project"
cd "$tmp"
"$project/install.sh"
codesign --verify --strict "$app"
diff -r "$build" "$app"
cmp "$project/Info.plist" "$app/Contents/Info.plist"
test "$(plutil -extract CFBundleIconFile raw "$app/Contents/Info.plist")" = Stopwatch.icns
test "$(plutil -extract LSUIElement raw "$app/Contents/Info.plist")" = true
cmp "$project/$icon" "$app/Contents/$icon"
iconutil --convert iconset --output "$tmp/Stopwatch.iconset" "$app/Contents/$icon"
for size in 16 32 128 256 512; do
    test -s "$tmp/Stopwatch.iconset/icon_${size}x${size}.png"
    test -s "$tmp/Stopwatch.iconset/icon_${size}x${size}@2x.png"
done

# An icon-only difference must invalidate an otherwise up-to-date signed build.
printf 'old icon' >"$build/Contents/$icon"
codesign --force --sign - "$build"
codesign --verify --strict "$build"
touch -t 200001010000 "$build" "$tmp/before"
"$project/build.sh"
test "$build" -nt "$tmp/before"
cmp "$project/$icon" "$build/Contents/$icon"
codesign --verify --strict "$build"

# Keep the real signed build and inject failures only in this temporary checkout.
touch "$app/obsolete"
mv "$app/Contents/$icon" "$tmp/previous.icns"
printf '#!/bin/sh\nexit 1\n' >"$project/build.sh"
expect_failure 'failed build'
test -f "$app/obsolete"
printf '#!/bin/sh\nexit 0\n' >"$project/build.sh"
printf '\n' >>"$build/Contents/Info.plist"
expect_failure 'invalid signature'
test -f "$app/obsolete"
cp "$project/Info.plist" "$build/Contents/Info.plist"

ditto "$build" "$tmp/Other build.app"
plutil -replace CFBundleIdentifier -string example.other "$build/Contents/Info.plist"
codesign --force --sign - "$build"
codesign --verify --strict "$build"
expect_failure 'wrong build identity'
test -f "$app/obsolete"
mv "$build" "$tmp/Rejected.app"
mv "$tmp/Other build.app" "$build"

chflags uchg "$app"
expect_failure 'locked destination'
chflags nouchg "$app"
test -f "$app/obsolete"
"$project/install.sh"
test ! -e "$app/obsolete"
diff -r "$build" "$app"
codesign --verify --strict "$app"

# Run a harmless stand-in, never the timer.
binary="$app/Contents/MacOS/Stopwatch"
printf '%s\n' '#include <unistd.h>' 'int main() { sleep(60); }' | clang -x c - -o "$binary"
"$binary" &
pid=$!
expect_failure 'running copy'
grep -q 'Quitting clears all tasks and timer readings' "$tmp/log"
kill -0 "$pid"
mv "$app" "$tmp/Other.app"
ditto "$build" "$app"
"$project/install.sh"
kill "$pid"
wait "$pid" 2>/dev/null || true
pid=''

plutil -replace CFBundleIdentifier -string example.other "$app/Contents/Info.plist"
expect_failure 'unrelated app'
test "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" = example.other
mv "$app" "$tmp/Unrelated.app"
touch "$app"
expect_failure 'conflicting file'
test -f "$app"
mv "$app" "$tmp/ordinary-file"
ln -s "$build" "$app"
expect_failure 'linked destination'
test -L "$app"
mv "$apps" "$tmp/Old Applications"
mkdir "$tmp/Elsewhere"
ln -s "$tmp/Elsewhere" "$apps"
expect_failure 'linked Applications folder'
test -L "$apps"
test ! -e "$tmp/Elsewhere/Stopwatch.app"

printf 'Installer checks passed.\n'
