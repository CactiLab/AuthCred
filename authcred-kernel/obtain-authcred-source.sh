#!/usr/bin/env bash
# Build the complete AuthCred kernel source tree for reading:
# fetch the Asahi Linux 6.5-14 kernel (tag asahi-6.5-14) and apply authcred.patch.
# The result is placed in a `linux` directory next to this script.
# Building the kernel does not use this tree; see docs/run-authcred.md for that.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ASAHI_COMMIT=f159fe3bd698c08338848acd148fb1bc54ab88d4   # tag asahi-6.5-14

if [[ -e "$SCRIPT_DIR/linux" ]]; then
    echo "Error: $SCRIPT_DIR/linux already exists; remove it first." >&2
    exit 1
fi

mkdir "$SCRIPT_DIR/linux"
cd "$SCRIPT_DIR/linux"
git init
git remote add origin https://github.com/AsahiLinux/linux.git
git fetch --depth 1 origin "$ASAHI_COMMIT"
git checkout FETCH_HEAD
git apply "$SCRIPT_DIR/authcred.patch"

echo "Done: the AuthCred source tree is in $SCRIPT_DIR/linux"
