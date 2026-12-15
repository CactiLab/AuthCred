#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo=$root/PKGBUILDs
commit=a1436c467ef481ab771f7e07ba32ea90c56b1d38
die() { echo "Error: $*" >&2; exit 1; }
mode=${1:-setup}
(( $# <= 1 )) || die "Use --help for usage."
case $mode in
    setup|--build-m1n1|--install-m1n1) ;;
    --help|-h)
        echo "Usage: bash setup-environment.sh [--build-m1n1|--install-m1n1]"
        echo "Install dependencies and fetch pinned PKGBUILDs. Optionally build m1n1"
        echo "or build and install it if missing or older. Never reboots."
        exit 0 ;;
    *) die "Unknown option: $mode" ;;
esac
(( EUID != 0 )) || die "Run as a regular user."
[[ $(uname -s) == Linux && $(uname -m) == aarch64 ]] || die "Requires ARM64 Asahi Linux."
sudo pacman -S --needed git base-devel fakeroot patch glibc linux-asahi-headers rustup pacman-contrib
rustup toolchain install 1.62.0 --component rust-src
rustup toolchain install 1.85.0

if [[ ! -e $repo ]]; then
    git clone --no-checkout https://github.com/asahi-alarm/PKGBUILDs.git "$repo"
    git -C "$repo" checkout --detach "$commit"
fi
[[ -d $repo/.git && $(git -C "$repo" rev-parse HEAD) == "$commit" ]] ||
    die "Expected $repo at $commit. Existing directory left untouched."
echo "Pinned recipes: $repo"

current=$(pacman -Q m1n1 2>/dev/null || true)
echo "Installed: ${current:-m1n1 missing}"
needs_m1n1=false
if pacman -T 'm1n1>=1.4.21' >/dev/null; then
    echo "The installed package satisfies the kernel dependency."
else
    [[ $? == 127 ]] || die "Could not check package dependencies."
    needs_m1n1=true
fi
if [[ $mode == --build-m1n1 || ( $mode == --install-m1n1 && $needs_m1n1 == true ) ]]; then
    # Export only committed files so local edits and stale packages cannot enter the build.
    parent=${BUILD_DIR:-$HOME/authcred-builds}
    mkdir -p "$parent"
    work=$(mktemp -d "$(cd "$parent" && pwd)/m1n1.XXXXXXXX")
    git -C "$repo" archive "$commit" m1n1 | tar -x -C "$work"
    cd "$work/m1n1"
    makepkg --syncdeps
    pkg=$(makepkg --packagelist)
    [[ -s $pkg && $(pacman -Qp "$pkg") == 'm1n1 1.4.21-1' ]] || die "Unexpected m1n1 package"
    echo "Built $pkg"
    if [[ $mode == --install-m1n1 ]]; then
        sudo pacman -U --needed "$pkg"
        echo "Reboot before running build-kernels.sh."
        exit 0
    fi
fi
if $needs_m1n1; then
    echo "To install the pinned bootloader, run bash setup-environment.sh --install-m1n1"
    exit 0
fi
echo "Keeping installed m1n1. Next: bash build-kernels.sh both --install"
