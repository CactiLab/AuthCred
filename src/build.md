## The Patch File

The patch file `0001-my-patch.patch` is for this repo: https://github.com/AsahiLinux/linux/tree/asahi-6.5-14 (tag: asahi-6.5-14).

## Install Asahi Alarm Arch Linux on Macbook
You need an Apple Mac device with Apple Silicon CPU. Our experiment uses Macbook with M1.
Visit [Asahi Alarm](https://asahi-alarm.org/) and download the installation script on your Mac.
Run the script and follow the instructions to finish installation.
If you succeed, you will see a running Arch Linux on your Mac device.

## Build a Customized Linux Kernel
### Install Dependancies
```shell
sudo pacman -Syu linux-asahi-headers rustup patch glibc
rustup toolchain install 1.62.0
```
### Download the Building Tool
```shell
git clone https://github.com/asahi-alarm/PKGBUILDs
```

### A Brief Introduction of Files We Need
Go to ```PKGBUILDs/linux-asahi```, this is the directory we need.
The ```PKGBUILD``` file specifies which kernel to use, where the customized files are, what name the kernel is, and many more.
The ```config``` file contains the configuration when compiling the Linux kernel.

### Modify the ```PKGBUILD``` file
Use this command to find your current ```m1n1``` version.
```shell
pacman -Qi m1n1
```
Replace with your version in this line:
```
_m1n1_version=1.4.2-1 # Change it to your version (pacman -Qi m1n1) 
```
If you wish to install the customized kernel alongside the existing ones:
```
pkgrel=2
pkgbase=linux-asahi-mykernel
pkgver="${_rcver}${_rcrel:+rc}${_rcrel}.asahi${_asahirel}${pkgrel}"

_package_kernel() {
  local kernel_pkgname="$1"
  local shortname="${kernel_pkgname#linux-asahi-mykernel}"
  [ -z "$shortname" ] && shortname="" || shortname="-edge"
  ...
  install -Dm644 "$O"/arch/arm64/boot/Image "$modulesdir/vmlinuz-mykernel${shortname}"
  install -Dm644 "$O"/arch/arm64/boot/Image "$pkgdir/boot/vmlinuz-mykernel${shortname}"
  ...
}
```
The `pkgrel` and `pkgbase` parameters are different from the orginal ones in the file, so your compiled customized kernel won't overwrite the current kernel.
You can choose which kernel to use on booting.

Next, specify which kernel to build.
If you wish to build one specific version of the kernel from Asahi, e.g., asahi-6.5-14, modify these lines:
```
_rcver=6.5
_asahirel=14
```
How does it work? Because these two parameters compose `_commit_id=asahi-${_rcver}${_rcrel+-rc}${_rcrel}-${_asahirel}` and the url in the `source` parameter specifys where to downlaod: `source=(https://github.com/AsahiLinux/linux/archive/${_commit_id}.tar.gz`.
If you wish to add a patch file (just like what AuthCred did):
```
source=(
  https://github.com/AsahiLinux/linux/archive/${_commit_id}.tar.gz
  config         # the main kernel config file
  0001-my-patch.patch
)
```
`0001-my-patch.patch` is the patch file. Please inlcude any files that will be used when compiling the kernel.

### Compile
Make sure to use the correct `0001-my-patch.patch` and `config` files.
If you wish to build AuthCred, you can use the files provided in this repo.
```shell
updpkgsums  # if any files in the source parameter (in the PKGBUILD file) are changed, execute it
MAKEFLAGS="-j8" makepkg -s -f   # compile, the number 8 is the quantity of threads of your CPU, 8 for M1
```

### Install the Kernel
After compiling the kernel, you will see two packages (file names may vary) in the current directory.
Install them:
```shell
sudo pacman -U linux-asahi-mykernel-6.5.asahi143-3-aarch64.pkg.tar.xz
sudo pacman -U linux-asahi-mykernel-headers-6.5.asahi143-3-aarch64.pkg.tar.xz
```
Update grub:
```shell
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo update-grub
```
Setup Initramfs:
```shell
sudo mkinitcpio -k <new-kernel-version> -g /boot/initramfs-mykernel.img
sudo mkinitcpio -k <new-kernel-version> -g /boot/initramfs-mykernel-edge.img
```
The `<new-kernel-version>` can be found in /usr/lib/modules/, for example, 6.5.14-asahi-mykernel-ARCH.
Then, reboot your computer, and you should find `6.5.14-asahi-mykernel` in the grub.
