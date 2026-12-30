#!/bin/bash
# Tests that need no device.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
mkdir -p build
swiftc -O -target arm64-apple-macosx13.0 app/Core.swift tests/main.swift -o build/tests
build/tests
tests/linux.sh
cupstestppd -W none ppd/Samsung_C480W.ppd
