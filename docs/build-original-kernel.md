# Build the Original Asahi 6.5-14 kernel

**Make sure you have read `docs/run-authcred.md` and understood it before reading this doc.**

Copy the `asahi-6.5-14-baseline/PKGBUILD` to `PKGBUILDs/linux-asahi`; copy the `asahi-6.5-14-baseline/config` to `PKGBUILDs/linux-asahi`;

Go to `PKGBUILDs/linux-asahi`.

```shell
cp asahi-6.5-14-baseline/PKGBUILD PKGBUILDs/linux-asahi
cp asahi-6.5-14-baseline/config PKGBUILDs/linux-asahi
cd PKGBUILDs/linux-asahi
```

Open the `PKGBUILDs/linux-asahi/PKGBUILD` file you just copied, find the m1n1 version at Line 10:

```conf
_m1n1_version=xxx
```

Replace `xxx` with the m1n1 version you just noted down, for example, `1.4.21`. (It should be 1.4.21)

```shell
cd PKGBUILDs/linux-asahi

updpkgsums
MAKEFLAGS="-j$(nproc)" makepkg -s -f

sudo pacman -U linux-asahi-ori-6.5.asahi144-4-aarch64.pkg.tar.xz
sudo pacman -U linux-asahi-ori-headers-6.5.asahi144-4-aarch64.pkg.tar.xz

sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo update-grub

sudo mkinitcpio -k 6.5.0-asahi-14-4-ARCH -g /boot/initramfs-ori-edge.img       # original
sudo mkinitcpio -k 6.5.0-asahi-14-4-ARCH -g /boot/initramfs-ori.img            # original
```