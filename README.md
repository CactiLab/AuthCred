# AuthCred
This repo contains the artifact of AuthCred. Please read this file before exploring the repo.

## Repo Directories
- `authcred-implementation`: The implementation code of AuthCred
    - `authcred.patch`: This is the `git diff` file based on the Asahi Linux 6.5-14
- `authcred-evaluation`: Evaluation scripts, and customized evaluation programs
- `cve-2023-2163-experiment`: The POC exploit of CVE-2023-2163

## How to Run AuthCred?

### Device You Need
An Apple Macbook Air with the M1 chip (2020) would be recommended.
This project may also work on other Apple Silicon devices.

### Insall Asahi Alarm
**Please make sure to backup your data before any operations, as the installation may break your MacOS.**

Visit https://asahi-alarm.org/ for the detailed instructions of isntalling.
Once you run the isntalling script, please strictly follow the instruction on your terminal.

Now boot into your Asahi Alarm Arch Linux system, and do the initial setup just as for any other Linux distrubte system first installation, and then you can proceed.

### Delete Asahi Alarm
**Please make sure to backup your data before any operations.**

You may want to delete the Asahi Alarm Arch system after the experiment.

Long press the startup button on your Macbook to cold boot to MacOS. Use DiskUtility to delete all the Asahi partitions. Delete in the **clock-wise** order.

Go the the macOS, type the command in your terminal:
```shell
diskutil list
```

Check where is the EFI parition of the Assahi Linux system, for example:
```shell
   4:                        EFI EFI - ASAHI             500.2 MB   disk0s4
```
Here, we got `disk0s4`, yours may be different.

Note down this partition (`/etc/disk0s4` in this case), then, delete this partition first using the command:
```shell
diskutil eraseVolume JHFS+ deive /dev/disk0s4
```
**Note**: Yours may NOT be `/dev/disk0s4`, never delete the wrong partition.

Next, open the diskutil GUI, delete the 2 Asahi Linux partitions in the close-wise order.

### Compile and Install (Custom) Kernels for Asahi Arch

This section will use the example of compiling and install the AuthCred kernel to your Asahi Arch Linux.
The same process also applys for the vulnerable kernels for testing `CVE-2023-2163`.

Please note that this tutorial uses the versions of software dated back to the development of AuthCred, the following tutorial will clarify which commit hash for the GitHub repo or version numbers.

You can also refer to this blog: https://codentium.com/building-the-linux-asahi-kernel/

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
After you enter Asahi Arch again, type this command in the terminal:
```shell
pacman -Qi m1n1
```
You will find your version of m1n1, like `1.4.21-1` (just ignore the dash, and note it down as `1.4.21`). Please note it down, and we will use it later.

#### Prepare Building Files for Your New Knerel
Go the the `linux-asahi` directory:
```shell
cd PKGBUILDs/linux-asahi
```
You can see the file `PKGBUILD` and `config`.

You can simply copy the `authcred-implementation/PKGBUILD`, `authcred-implementation/config`, and `authcred-implementation/authcred.patch` files to `PKGBUILDs/linux-asahi`.

Please double check the `PKGBUILD` file.

Find this line, usually at Line 10:
```conf
_m1n1_version=xxx
```
Replace `xxx` with the real `m1n1` version number we got, for example `1.4.21`.

Please also note that the `PKGBUILD` file contains kernel's name, if you later need to isntall multiple kernel, please make sure use unique names.
You can find `pkgrel=3` in `authcred-implementation/PKBGUIL`.
You can also search for 'authcred' (we gave the kernel this name, it can be anything) in the file, so you will know which place to modify if you need to.
If you are not sure about this, just leave it, but be sure to double check the `m1n1` version number.

After these files are done, execute:
```shell
updpkgsums
```

#### Build
```shell
MAKEFLAGS="-j8" makepkg -s -f   # 8 is the parallel numbers, you can check your number of logic cores uing nproc, and use this number
```
Some packages may be installed automatically.

If you see this error: ==> ERROR: Cannot find the fakeroot binary., install necessary packages.
```shell
sudo pacman -S fakeroot
sudo pacman -S base-devel
```
After installing, execute `makepkg` again.

The compilation will take about 40 minutes on a 2020 Macbook Air. Now, grab a coffee and wait for it, until you see the complaiotn complete without any errors.

Then, you will see two packages in the same directory, for example:
```shell
linux-asahi-authcred-6.5.asahi143-3-aarch64.pkg.tar.xz
linux-asahi-authcred-headers-6.5.asahi143-3-aarch64.pkg.tar.xz
```

#### Install
```shell
sudo pacman -U linux-asahi-authcred-6.5.asahi143-3-aarch64.pkg.tar.xz
sudo pacman -U linux-asahi-authcred-headers-6.5.asahi143-3-aarch64.pkg.tar.xz
```
Replace the packets with the real file names.
Type `Y` when prompted to proceed the installation.

Update `grub` and create `initramfs` images:
```shell
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo update-grub
sudo mkinitcpio -k 6.5.0-asahi-14-3-ARCH -g /boot/initramfs-authcred.img
sudo mkinitcpio -k 6.5.0-asahi-14-3-ARCH -g /boot/initramfs-authcred-edge.img
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo update-grub
```
`6.5.0-asahi-14-3-ARCH` is the kernel name, it can be found in `/usr/lib/modules/`, please use your names.
If you use the `PKGBUILD` file in the `authcred-implementation` directory, the name should be the same as this one.

#### Use Authcred
Reboot your computer, and at the `grub` page, you should see the new Authcred kernel installed. chose it and enter.

## Want to Build Vulernable Kernels to test CVEs?

**Important**: Make sure you have read the [Compile and Install (Custom) Kernels for Asahi Arch](#compile-and-install-custom-kernels-for-asahi-arch) before reading this section.

Go to the `PKGBUILDs/linux-asahi` directory.

Please note that you can only keep one copy of the `config` and `PKGBUILD` files in this directory.

Copy these two patch files to the `PKGBUILDs/linux-asahi` directory.
```shell
authcred-implementation/authcred.patch
cve-2023-2163-experiment/patch-for-cve-ori-kernel.patch
```

Copy the config file to the `PKGBUILDs/linux-asahi` directory.
```shell
cve-2023-2163-experiment/config
```
This config file says we want to roll back the upstream patch for CVE-2023-2163.
And it is for both vulnerable kernels with and without Authcred.

If you want to build the vulnerable kernel **without** Authcred, copy `cve-2023-2163-experiment/PKGBUILD.cve.ori` to `PKGBUILDs/linux-asahi`, and rename it to `PKGBUILD`.

If you want to build the vulnerable kernel **with** Authcred, copy `cve-2023-2163-experiment/PKGBUILD.cve.authcred` to `PKGBUILDs/linux-asahi`, and rename it to `PKGBUILD`.

Dont forget to create `initramfs`:
```shell
sudo mkinitcpio -k 6.5.0-asahi-14-5-ARCH -g /boot/initramfs-cve-test-authcred.img
sudo mkinitcpio -k 6.5.0-asahi-14-5-ARCH -g /boot/initramfs-cve-test-authcred-edge.img
sudo mkinitcpio -k 6.5.0-asahi-14-6-ARCH -g /boot/initramfs-cve-test-ori-edge.img
sudo mkinitcpio -k 6.5.0-asahi-14-6-ARCH -g /boot/initramfs-cve-test-ori.img
```
Again, find the correct kernel name, unless you keep the `PKGBUILD` files we priovided.

If you don't know what these are about, then go back to read [Compile and Install (Custom) Kernels for Asahi Arch](#compile-and-install-custom-kernels-for-asahi-arch).

## Want to Recplicate the CVE to test Authcred's Efficiency?

**Disclaimer**: We did not making a new exploit, CVE-2023-2163 is well-documented and has the upstream fix.
You can find the POC exploit from Google security research GitHub repo (https://github.com/google/security-research/tree/master/pocs/linux/cve-2023-2163).
Use the exploit as well as our porting at your own risk.

You need to do the exploit experiment in the ([vulnerable kernels](#want-to-build-vulernable-kernels-to-test-cves). Make sure to read this section and get your vulnerable kernels ready before exploiting.

The `cve-2023-2163-experiment/cve-2023-2163` directory contains what you need.
The `exploit_probe.c` file is our porting to AArch64.

To compile: use the Makefile or 
```shell
gcc -static -Wall -Wextra -o exploit_probe -I include/ exploit_prims.c exploit_probe.c kernel_helpers.c
```

Then run the exploit with `sudo`:
```shell
sudo ./exploit_probe
```
You can also redirect the output to a file.

Immediately after running the exploit, you can check the return code of the exploting program.
```shell
rc=$?
echo "exit=$rc"
```

Why using `sudo`?
Well, it just acquires the `CAP_SYS_ADMIN` capacity which is necessary for the CVE (https://access.redhat.com/security/cve/cve-2023-2163).
We then drop the UID to 65534, make sure it is not root before the exploit.
Please check the paper for more details.
It doesn't mean we use the root use to open and read `/etc/shadow` directly.

## Want to Read AuthCred Code?
Currently, we only have patch files, which is not read-friendly.
To get the full code, please get the original Asahi kernel code and apply the patch files.

### Clone the Original Code Repo
As the repo has too many commit logs, you may need to use `--depth 1` to save storage and cloning time.
```shell
mkdir linux
cd linux
git init
git remote add origin https://github.com/AsahiLinux/linux.git
git fetch --depth 1 origin f159fe3bd698c08338848acd148fb1bc54ab88d4
git checkout FETCH_HEAD
```

### Apply the Patch
```shell
cd linux
git apply authcred-implementation/authcred.patch
```

## Evaluation

You can find all evaluation scripts in the `authcred-evaluation` directory.


### lmbench
https://github.com/intel/lmbench.git

commit hash we used:
```shell
701c6c35b0270d4634fb1dc5272721340322b8ed
```
```shell
git clone https://github.com/intel/lmbench.git
cd lmbench
git checkout 701c6c35b0270d4634fb1dc5272721340322b8ed
```
`authcred-evaluation/lmbench/lat_syscall.c` contains the cred syscall benchmarks we added.
You can use this source file when compiling lmbench.

### nbench
Version: 2.2.3

Download at:
http://www.math.utah.edu/~mayer/linux/nbench-byte-2.2.3.tar.gz

### apache httpd
Version: 2.4.66

Download at:
https://archive.apache.org/dist/httpd/httpd-2.4.66.tar.gz

Create test files:
```shell
# Go to your Apache document root
cd /usr/local/apache2/htdocs/
# Create a 1KB file
sudo dd if=/dev/urandom of=1kb.bin bs=1K count=1
# Create a 10KB file
sudo dd if=/dev/urandom of=10kb.bin bs=1K count=10
# Create a 1000KB file
sudo dd if=/dev/urandom of=1000kb.bin bs=1K count=1000
```

Open the Apache service before doing the httpd requests.

```shell
sudo /usr/local/apache2/bin/apachectl start # start the Apache server
sudo /usr/local/apache2/bin/apachectl stop  # stop the Apache server
```

### phoronix
Version: 10.8.4

Download at: 
https://github.com/phoronix-test-suite/phoronix-test-suite/releases/download/v10.8.4/phoronix-test-suite-10.8.4.tar.gz

Test cases:
```shell
pts/build-php
pts/c-ray
pts/cyclictest
pts/encode-flac
pts/encode-mp3
pts/fhourstones
pts/git
pts/hadoop
pts/hackbench
pts/java-jmh
pts/luajit
pts/nginx
pts/openssl
pts/pgbench
pts/phpbench
pts/compress-pbzip2
pts/polybench-c
pts/pybench
pts/schbench
system/sqlite
pts/stress-ng
```

### io_uring

If you don't have ```fio``` installed, you can either donwload it from a package manager like pacman or compile it from the source.
Make sure you can run ```fio``` directly from your terminal.

We compiled using this repo: https://github.com/axboe/fio.git (commit hash: c76c61b0fbe1b90a7886b8790805cf9903285074)

We ran the evaluation script 20 times for both baseline and Authcred in the following order:

```shell
cd authcred-evaluation/iouring
mkdir results
# reboot to authcred
authcred-evaluation/iouring/run-tests-sessions.sh authcred session1 5
# reboot to baseline
authcred-evaluation/iouring/run-tests-sessions.sh baseline session1 5
# reboot to baseline
authcred-evaluation/iouring/run-tests-sessions.sh baseline session2 5
# reboot to authcred
authcred-evaluation/iouring/run-tests-sessions.sh authcred session2 5
python authcred-evaluation/analyze-sessions-1.py
```