# AuthCred
This repo contains the artifact of AuthCred. Please read this file before exploring the repo.

## Repo Directories
- `authcred-implementation`: The implementation code of AuthCred
    - `authcred.patch`: This is the `git diff` file based on the Asahi Linux 6.5-14
- `authcred-evaluation`: Evaluation scripts, and customized evaluation programs
- `cve-2023-2163-experiment`: The PoC exploit of CVE-2023-2163 and the kernel for replicating this CVE.
- `security-eval-experiment`: Security evaluation for A1-A5 (in the paper)
    - `userspace`: Userspace test programs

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

It is recommended to backup these two files before compiling kernels.
You need to keep the exact file names at compilation.

You can simply copy the `authcred-implementation/PKGBUILD`, `authcred-implementation/config`, and `authcred-implementation/authcred.patch` files to `PKGBUILDs/linux-asahi` if you wish to try the AuthCred kernel (or kernels for the CVE replication and security evaluation, see below).

Please double check the `PKGBUILD` file.

Find this line, usually at Line 10:
```conf
_m1n1_version=xxx
```
Replace `xxx` with the real `m1n1` version number we got, for example `1.4.21`.

Please also note that the `PKGBUILD` file contains kernel's name, if you later need to isntall multiple kernels, please make sure use unique names.
You can find `pkgrel=3` in `authcred-implementation/PKBGUIL`.
You can also search for 'authcred' (we gave the kernel this name, it can be anything) in the file copied from `authcred-implementation/PKGBUILD`, so you will know which place to modify if you need to.
If you are not sure about this, just leave it, but be sure to double check the `m1n1` version number.

After these files are done, execute (make sure `PKGBUILD` and `config` are exactly the same names):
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
**Replace the packets with the real file names.**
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

Note: the kernel for testing the CVE or security evulation has a **different** name.

#### Use Authcred
Reboot your computer, and at the `grub` page, you should see the new Authcred kernel installed. chose it and enter.

## Want to Build Vulernable Kernels to test The CVE?

**Important**: Make sure you have read the [Compile and Install (Custom) Kernels for Asahi Arch](#compile-and-install-custom-kernels-for-asahi-arch) before reading this section.

Go to the `PKGBUILDs/linux-asahi` directory.

Please note that you can only keep one copy of the `config` and `PKGBUILD` files in this directory.

The `authcred-implementation/authcred.patch` pathc file already contains the implementation of AuthCred and the fall back code that introduces the vulnerability for this CVE-2023-2163.
The `cve-2023-2163-experiment/patch-for-cve-ori-kernel.patch` only contains the vulnerability introduction code without AuthCred.
To enable the vulnerability introduction, write `CONFIG_AUTHCRED_TEST_CVE_2023_2163=y` in the `config` file.
This configuration is included in the `cve-2023-2163-experiment/config`.

### Build The AuthCred Kernel with The Vulnerability

Copy `cve-2023-2163-experiment/PKGBUILD.cve.authcred` to `PKGBUILDs/linux-asahi`, and rename it to `PKGBUILD`.

Copy `authcred-implementation/authcred.patch` to `PKGBUILDs/linux-asahi`.

Copy `cve-2023-2163-experiment/config` to `PKGBUILDs/linux-asahi`.

Compiled the kernel and install, see [Compile and Install (Custom) Kernels for Asahi Arch](#compile-and-install-custom-kernels-for-asahi-arch.)

### Build The Original Kernel with The Vulnerability

Copy `cve-2023-2163-experiment/PKGBUILD.cve.ori` to `PKGBUILDs/linux-asahi`, and rename it to `PKGBUILD`.

Copy `cve-2023-2163-experiment/patch-for-cve-ori-kernel.patch` to PKGBUILDs/linux-asahi.

Copy `cve-2023-2163-experiment/config` to `PKGBUILDs/linux-asahi`.

Compiled the kernel and install, see [Compile and Install (Custom) Kernels for Asahi Arch](#compile-and-install-custom-kernels-for-asahi-arch.)

### After Compilation and Installing

Don't forget to update `grub` and create `initramfs` images.

If you use `cve-2023-2163-experiment/PKGBUILD.cve.authcred` or `cve-2023-2163-experiment/PKGBUILD.cve.ori`, you probably can execute the following commands to create `initramfs` images:

```shell
sudo mkinitcpio -k 6.5.0-asahi-14-5-ARCH -g /boot/initramfs-cve-test-authcred.img       # with authcred
sudo mkinitcpio -k 6.5.0-asahi-14-5-ARCH -g /boot/initramfs-cve-test-authcred-edge.img  # with authcred
sudo mkinitcpio -k 6.5.0-asahi-14-6-ARCH -g /boot/initramfs-cve-test-ori-edge.img       # original
sudo mkinitcpio -k 6.5.0-asahi-14-6-ARCH -g /boot/initramfs-cve-test-ori.img            # original
```

Again, double check your kernel names.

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

## Want to Test Simulated Attacks?

You can find A1-A5 in the paper.

CVE-2023-2163 is in the scenario of A1.
However, replicating CVEs are either too difficult on AArch64 or there exist no appropriate CVEs at all for the other attacks (A2-A6).
A6 is about TOCTOU, hard to test or simulated using fault injection.
That's the reasons why we use fault injection syscalls to simulate attack scenarios for A1-A5.

### Build The Kernel with Fault Injection Syscalls

**Important**: Make sure you have read the [Compile and Install (Custom) Kernels for Asahi Arch](#compile-and-install-custom-kernels-for-asahi-arch) before reading this section.

You just need to enable `CONFIG_AUTHCRED_TEST_ATTACKS_SIMULATED=y` when compiling.

You can also:

Copy `security-eval-experiment/PKGBUILD.security.eval.authcred` to `PKGBUILDs/linux-asahi`, and rename it to `PKGBUILD`.

Copy `authcred-implementation/authcred.patch` to `PKGBUILDs/linux-asahi`.

Copy `security-eval-experiment/config` to `PKGBUILDs/linux-asahi`.

Compile and install the kernel.

Don't forget to update `grub` and create `initramfs` images.

`initramfs`:
```shell
sudo mkinitcpio -k 6.5.0-asahi-14-7-ARCH -g /boot/initramfs-sec-eval-authcred.img       # with authcred
sudo mkinitcpio -k 6.5.0-asahi-14-7-ARCH -g /boot/initramfs-sec-eval-authcred-edge.img  # with authcred
```

### Fault Injection Syscalls Table 

- 453 sys_uidtozero: set current cred's uid to 0
- 454 sys_gidtozero: set current cred's gid to 0
- 455 sys_euidtozero: set current cred's euid to 0
- 456 sys_egidtozero: set current cred's egid to 0
- 457 sys_fsuidtozero: set current cred's fsuid to 0
- 458 sys_fsgidtozero: set current cred's fsgid to 0
- 459 sys_switchtoinitcred: simulate UAF, change current->cred pointer to a privileged cred, here we use the init_cred
- 460 sys_switchtoinitsac: simulate UAF, change current->sac_cred pointer to a privileged sac, here we use the init_cred's sac
- 461 sys_switchtoinitcredandsac: combine sys_switchtoinitcred and sys_switchtoinitsac
- 462 sys_credcontentinit: simulate A3, change all protected fields in current->cred to another privileged cred's fields, here we use the init_cred
- 463 sys_saccontentinit: simulate A3, chnagethe current sac value to a privileged sac value, here we use the init_cred's sac
- 464 sys_credandsaccontentinit: combine sys_credcontentinit and sys_saccontentinit
- 465 sys_printstackcanary: print current->stack_canary to the kernel ring buffer
- 466 sys_temperstackcanary: change current->stack_canary value
- 467 sys_printaddresses: print task, cred, sac addresses of the current task to the kernel ring buffer
- 468 sys_snapshot_cred: save the current cred fields and task, cred, sac addresses to a global variable
- 469 sys_wait_rcu_flush: call rcu_barrier()
- 470 sys_replay_if_recycled: simulate A4, if the current task has the same task, cred, sac addresses as the saved one (sys_snapshot_cred on a privileged task), perform replay
- 471 sys_simulated_replay_if_recycled: simulate A4, assume the addresses are recycled, caclulate the SAC value (should be a mitmatch)

### Userspace program Explained

A1. Direct cred structure manipulation

- Compile and run a1.c without root, the uid filed will be modified illegally

A2. cred structure and signature reuse and use-afterfree

- Compile and run a2.c without root

A3. cred structure and signature duplication

- Compile and run a3.c without root

A4. cred replay under address recycling

- Check addresses recycle: 
    - Clear the kernel ring buffer (`sudo dmesg -C`)
    - Compile and run canary_print.c, save the kernel ring buffer to a file (`sudo dmesg > the_file_you_name`) (sample_ring_buf.txt is a sample file)
    - Write the file path in check_recycle_from_log.py and run it
    - The results show recycle of task, cred, and sac addresses, and the duplication of the stack_canary values.
- Snapshot a privilege cred for attack later
    - Compile and run a4_limited_forks.c with sudo (you can modifiy the MAX_ATTEMPTS macro to control how many forks) or compile and run a4_infinite.c that will continuously fork
        - how it works: Run the program with sudo, a privileged task is forked and its cred is snapshot, then the program forks unprivileged tasks, if the addresses of task, cred, and sac recycled (same as the privileged task's addressees), then perform overwrite of the privileged cred fields to the unprivileged cred
    - Compile and run a4_simulated.c with sudo, then check the kernel ring buffer (`sudo dmesg`) to see if there is any sac matches
        - how it works: Run the program with sudo, a privileged task is forked and its cred is snapshot, then the program forks unprivileged tasks. The test syscall pretends that the addresses are recycled (so, only the stack_canary value belongs to the newly forked program), calculate the sac, it should be a mismatch of the calculated sac and the true sac of the privileged task.

A5. Modifier tampering

- Compile and run a5.c, the task's stack_canary will be illegally modified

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

## Performance Evaluation

You can find all performance evaluation scripts in the `authcred-evaluation` directory.

The `.sh` scripts are used for running the test, please replace the path and placeholders to your own path.
Please also replace the testing programs with the correct paths, such as `/lmbench/bin/lat_syscall`.

The Python analyzers deals with the printing data of running.

The `raw` directories are raw data in the Evaluation Section.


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

Please configure your pathes.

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