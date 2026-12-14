# Run AuthCred

## Hardware Requirement

You need an Apple Silicon device to run AuthCred.

We used an **MacBook Air (M1, 2020), Model A2337**.
This device works without compatibility issues.
Other Apple Silicon devices should also work, but we didn't test AuthCred on any other devices.

## Insall Asahi Alarm

Asahi Alarm is a project to run an Arch Linux on your Apple Silicon device.

**Please make sure to backup your data before any operations, as the installation may break your MacOS.**

Visit https://asahi-alarm.org/ for the detailed instructions of installation.
Once you run the installing script, please strictly follow the instruction on your terminal.

Now boot into your Asahi Alarm Arch Linux system, and do the initial setup just as for any other Linux distrubte system first installation.

## Compile Kernels on Asahi

The following content will clarify the software versions or Git commit hash we used dataed back to the development of AuthCred.

Boot your Apple device to the Asahi system you just installed.

### Environment Setup

#### Install packages
```shell
sudo pacman -Syu linux-asahi-headers rustup patch glibc
rustup toolchain install 1.62.0
```

#### Preapre `PKGBUILDs` (Commit hash: a1436c467ef481ab771f7e07ba32ea90c56b1d38)
```shell
git clone https://github.com/asahi-alarm/PKGBUILDs.git
cd PKGBUILDs
git checkout a1436c467ef481ab771f7e07ba32ea90c56b1d38
```

#### Build `m1n1`
```shell
cd PKGBUILDs/m1n1
makepkg -s
```
If the compilation succeeds, you will see the package file in the current directory (`PKGBUILDs/m1n1`), something like `m1n1-1.4.2-1aarch64.pkg.tar.xz`.
Then, install it and reboot your computer.
```shell
sudo pacman -U m1n1-1.4.2-1aarch64.pkg.tar.xz
```
After rebooting, type this command in the terminal:
```shell
pacman -Qi m1n1
```
You will find your version of m1n1, like `1.4.21-1` (just ignore the dash and the following numbers, and note it down as `1.4.21`).

**Please note it down, and we will use it later.**

### Compile and Install the AuthCred Kernel

AuthCred is implemented based on the 6.5-14 Asahi Linux kekrnel.

#### Kernel Building and Config Files Explained

Go the the `linux-asahi` directory:
```shell
cd PKGBUILDs/linux-asahi
```
You can see the file `PKGBUILD` and `config`.
These are the kernel building and config files.

The `PKGBUILD` file specifies the kernel metadata, such as the kernel name and the pathch files to use when building.

The `config` file is the kernel confirguation file, you can disable and enable options spcified in the Kconfig file.

#### Prepare `PKGBUILD` and `config` files for AuthCred

Copy the AuthCred kernel patch, PKGBUILD, and config files from the `authcred-implementation` directory to your `PKGBUILDs/linux-asahi` directory.

Go to `PKGBUILDs/linux-asahi` for the following steps.

```shell
cp authcred-implementation/authcred.patch PKGBUILDs/linux-asahi
cp authcred-implementation/PKGBUILD PKGBUILDs/linux-asahi
cp authcred-implementation/config PKGBUILDs/linux-asahi
cd PKGBUILDs/linux-asahi
```

Open the `PKGBUILDs/linux-asahi/PKGBUILD` file you just copied, find the m1n1 version at Line 10:

```conf
_m1n1_version=xxx
```

Replace `xxx` with the m1n1 version you just noted down, for example, `1.4.21`.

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
`6.5.0-asahi-14-3-ARCH` is the kernel name, it can be found in `/usr/lib/modules/`, please use your names in the case you didn't used the `authcred-implementation/PKGBUILD` file.

Reboot your computer, select the AuthCred kernel at grub.