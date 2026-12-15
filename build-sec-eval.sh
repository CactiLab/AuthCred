#!/usr/bin/env bash
# Run as a regular user with: bash build-all-kernels.sh
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
parent=${BUILD_DIR:-$HOME/authcred-builds}
die() { echo "Error: $*" >&2; exit 1; }

(( $# == 0 )) || die "Run without arguments."
(( EUID != 0 )) || die "Run as a regular user."
[[ $(uname -s) == Linux && $(uname -m) == aarch64 ]] || die "Requires ARM64 Asahi Linux."
for tool in sudo pacman makepkg updpkgsums; do
    command -v "$tool" >/dev/null || die "Missing $tool. Run setup-environment.sh first."
done

# Share the verified kernel archive across both builds and future runs.
mkdir -p "$parent/sources"
parent=$(cd "$parent" && pwd)
export SRCDEST="$parent/sources"
archive="$SRCDEST/asahi-6.5-14.tar.gz"
local_archive="$root/authcred-kernel/asahi-6.5-14.tar.gz"
url="https://github.com/AsahiLinux/linux/archive/refs/tags/asahi-6.5-14.tar.gz"
sha256=a1bd61025ba10a15c7f56d19dae586230b0a655a9a014d0c670714b277645cad

verify_archive() {
    local actual
    actual=$(sha256sum < "$1")
    [[ ${actual%% *} == "$sha256" ]] || die "SHA-256 mismatch for $1. Expected $sha256."
}

if [[ -f $archive ]]; then
    echo "Using cached archive: $archive"
    verify_archive "$archive"
else
    tmp=$(mktemp "$archive.part.XXXXXXXX")
    trap 'rm -f -- "$tmp"' EXIT
    if [[ -f $local_archive ]]; then
        echo "Copying $local_archive to $archive"
        cp -- "$local_archive" "$tmp"
    else
        echo "Downloading $url"
        curl --fail --location --show-error --output "$tmp" "$url"
    fi
    verify_archive "$tmp"
    mv "$tmp" "$archive"
    trap - EXIT
fi

work=$(mktemp -d "$parent/build.XXXXXXXX")
echo "Build directory: $work"
packages=()
names=()

build_kernel() {
    local src="$root/$1" name="$2" file list pkg
    local base="linux-asahi-$2"
    local -a built
    local kernel="" headers="" package_name
    local s1="$root/authcred-kernel"

    echo "Building $base"
    mkdir "$work/$name"
    cd "$work/$name"

    # Copy only the recipe, configuration and patches. Normalize Windows line endings.
    for file in "$src/PKGBUILD.security.eval.authcred" "$src/config" "$s1"/*.patch; do
        [[ -f $file ]] || continue
        sed 's/\r$//' "$file" > "$(basename "$file")"
    done
    mv PKGBUILD.security.eval.authcred PKGBUILD

    # Refresh checksums in the copy only. Reject a changed Asahi 6.5-14 archive.
    updpkgsums
    grep -Fq "$sha256" PKGBUILD ||
        die "Unexpected upstream kernel checksum for $base"
    MAKEFLAGS="-j$(nproc)" makepkg --syncdeps

    # Ask makepkg for filenames and check the names inside both archives.
    list=$(makepkg --packagelist)
    mapfile -t built <<< "$list"
    for pkg in "${built[@]}"; do
        package_name=$(pacman -Qqp "$pkg")
        case "$package_name" in
            "$base") kernel=$(realpath "$pkg") ;;
            "$base-headers") headers=$(realpath "$pkg") ;;
            *) die "Unexpected package: $package_name" ;;
        esac
    done
    [[ -n $kernel && -n $headers ]] || die "Expected $base and $base-headers"
    packages+=("$kernel" "$headers")
    names+=("$name")
}

# Build list: recipe directory followed by the kernel's boot image suffix.
build_kernel security-evaluation sec-eval-authcred
printf 'Built %s\n' "${packages[@]}"

# Leave boot files alone unless the user explicitly chooses installation.
if ! read -r -p "Install both kernels and headers and update GRUB? [y/N] " answer; then exit 0; fi
[[ $answer == y || $answer == Y ]] || exit 0

[[ -f /boot/grub/grub.cfg ]] || die "Check that /boot is mounted and GRUB is configured."
command -v grub-mkconfig >/dev/null && command -v mkinitcpio >/dev/null ||
    die "Installation requires grub-mkconfig and mkinitcpio."
pacman -T 'm1n1>=1.4.21' >/dev/null || die "Run setup-environment.sh --install-m1n1 first."
sudo pacman -U "${packages[@]}"
for name in "${names[@]}"; do
    release=$(pacman -Qlq "linux-asahi-$name" |
        sed -n 's|^/usr/lib/modules/\([^/]*\)/pkgbase$|\1|p')
    [[ $release =~ ^[[:alnum:]_.+-]+$ ]] || die "Cannot identify installed kernel release for $name"
    for suffix in '' -edge; do
        sudo mkinitcpio -k "$release" -g "/boot/initramfs-$name$suffix.img"
    done
done
sudo update-grub
sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "Check the generated GRUB entries before rebooting. Keep a working fallback kernel."
