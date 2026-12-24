#!/bin/sh
set -eu
cd "$(dirname "$0")"

./build.sh
open -g "dist/Stopwatch.app"
