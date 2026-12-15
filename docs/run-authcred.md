# Run AuthCred

## Hardware Requirement

You need an Apple Silicon device to run AuthCred.

We used an **MacBook Air (M1, 2020), Model A2337**.
This device works without compatibility issues.
Other Apple Silicon devices should also work, but we didn't test AuthCred on any other devices.

## Install Asahi Alarm

Asahi Alarm is a project to run an Arch Linux on your Apple Silicon device.

**Please make sure to back up your data before any operations, as the installation may break your macOS.**

Visit https://asahi-alarm.org/ for the detailed instructions of installation.
Once you run the installing script, please strictly follow the instruction on your terminal.

Now boot into your Asahi Alarm Arch Linux system, and do the initial setup just as for any other first-time Linux installation.

## Compile Kernels on Asahi

### Automated build

#### Environment Setup

From the repository root on an up-to-date Asahi ALARM system, run
[environment setup](../setup-scripts/setup-environment.sh) as a regular user.

```bash
bash setup-environment.sh
```

Setup installs dependencies and clones the pinned recipes into
`PKGBUILDs/` in this repository. The upstream kernel recipe targets
6.13.8. The [kernel script](../build-kernels.sh) instead uses the two
local Asahi Linux 6.5-14 recipes. It selects Rust 1.62.0 for the build
without changing your default. Both recipes also install Rust 1.85.0.

The kernel packages require `m1n1 >= 1.4.21`. The reference machine had
`1.4.21-1`. If the installed version satisfies the dependency, skip the
bootloader step. To rebuild the pinned package without installing it,
use `bash setup-environment.sh --build-m1n1`.

If setup reports a missing or older version, back up your system first.
Run `bash setup-environment.sh --install-m1n1` to build and install the
pinned package. Reboot manually after installation before continuing.

#### Kernels Compilation and Installation

We have 5 experiments kernels, run the corresponding scirpts without using root.

- Original 6.5-14 kernel: `setup-scripts/build-ori.sh`
- AuthCred Kernel: `setup-scripts/build-authcred.sh`
- Original kernel with CVE vulnerability: `setup-scripts/build-cve-ori.sh`
- Authcred Kernel with CVE vulnerability: `setup-scripts/build-cve-authcred.sh`
- Security evaluation kernel: `setup-scripts/build-sec-eval.sh`

After installing, you can delete the ~/authcred-build/build.* directories to free up space.
These are building files.


### Manual build

The following steps are an alternative to the automated scripts.
Start each command block at the repository root unless otherwise specified.

#### Install packages
```shell
sudo pacman -S --needed git base-devel pacman-contrib linux-asahi-headers rustup patch glibc
rustup toolchain install 1.62.0 --component rust-src
export RUSTUP_TOOLCHAIN=1.62.0
```

#### Prepare the pinned recipes

Skip this step if setup already cloned the pinned repository.

```shell
git clone https://github.com/asahi-alarm/PKGBUILDs.git
git -C PKGBUILDs checkout --detach a1436c467ef481ab771f7e07ba32ea90c56b1d38
```

#### Check the bootloader dependency

```shell
pacman -Q m1n1
```

If the installed version is older than 1.4.21 or missing, follow the
bootloader installation instructions above. After rebooting, export
`RUSTUP_TOOLCHAIN=1.62.0` again in the new shell.

### Compile and Install the AuthCred Kernel

AuthCred is implemented based on the 6.5-14 Asahi Linux kernel.

#### Kernel Building and Config Files Explained

The `PKGBUILDs/linux-asahi/` directory contains `PKGBUILD` and `config`.

The `PKGBUILD` file specifies the kernel metadata, such as the kernel name and the patch files to use when building.

The `config` file is the kernel configuration file, you can disable and enable options specified in the Kconfig file.

#### Prepare `PKGBUILD` and `config` files for AuthCred

Copy the AuthCred kernel patch, PKGBUILD, and config files from the `authcred-kernel` directory to your `PKGBUILDs/linux-asahi` directory.

Run the following commands from the repository root.

```shell
cp authcred-kernel/authcred.patch PKGBUILDs/linux-asahi
cp authcred-kernel/PKGBUILD PKGBUILDs/linux-asahi
cp authcred-kernel/config PKGBUILDs/linux-asahi
cd PKGBUILDs/linux-asahi
```

Keep the existing minimum dependency `_m1n1_version=1.4.21`.
Continue in the same shell in `PKGBUILDs/linux-asahi/`.

#### Compile and Install

```shell
updpkgsums  # update hash values
MAKEFLAGS="-j$(nproc)" makepkg -s -f    # compile
```

If you see this error: ==> ERROR: Cannot find the fakeroot binary., install necessary packages.
```shell
sudo pacman -S fakeroot
sudo pacman -S base-devel
```
After installing, execute `MAKEFLAGS="-j$(nproc)" makepkg -s -f` again.

Wait for the compilation finishes without errors.

Then, you will see two built packages in the same directory (`PKGBUILDs/linux-asahi`), for example:

```shell
linux-asahi-authcred-6.5.asahi143-3-aarch64.pkg.tar.xz
linux-asahi-authcred-headers-6.5.asahi143-3-aarch64.pkg.tar.xz
```
These are the built kernel, install it:

```shell
sudo pacman -U linux-asahi-authcred-6.5.asahi143-3-aarch64.pkg.tar.xz
sudo pacman -U linux-asahi-authcred-headers-6.5.asahi143-3-aarch64.pkg.tar.xz
```

**Replace the packets with the real file names.**
Type `Y` when prompted to proceed the installation.

Update `grub` and create `initramfs` images:
```shell
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo update-grub
sudo mkinitcpio -k 6.5.0-asahi-14-3-ARCH -g /boot/initramfs-authcred.img
sudo mkinitcpio -k 6.5.0-asahi-14-3-ARCH -g /boot/initramfs-authcred-edge.img
```
`6.5.0-asahi-14-3-ARCH` is the kernel name, it can be found in `/usr/lib/modules/`, please use your names in the case you didn't used the `authcred-kernel/PKGBUILD` file.

Reboot your computer, select the AuthCred kernel at grub.
