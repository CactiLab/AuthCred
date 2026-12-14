# Replicate CVE-2023-2163

## Requirements

Make sure to boot the kernel with the CVE vulnerability.
See `docs/kernels-for-cve-and-security-eval.md` for compiling the vulnerable kernel with and without AuthCred.
You can test the exploit on both vulnerable kernels.

## Exploit Files

The `cve-2023-2163-experiment/cve-2023-2163` directory contains exploit files.
The `exploit_probe.c` file is our porting to AArch64.

## Compile the Exploit

To compile: use the Makefile or 
```shell
gcc -static -Wall -Wextra -o exploit_probe -I include/ exploit_prims.c exploit_probe.c kernel_helpers.c
```
## Run the exploit

Then run the exploit with `sudo`:
```shell
sudo ./exploit_probe
```

Immediately after running the exploit, check the return code of the exploting program.
```shell
rc=$?
echo "exit=$rc"
```

## Explanation of Using `sudo`

The exploit acquires the `CAP_SYS_ADMIN` capacity which is necessary for the CVE (https://access.redhat.com/security/cve/cve-2023-2163).
It then drops the UID to 65534 to make sure it is not root before the real exploit.
It doesn't mean the program uses root to open and read `/etc/shadow` directly.
Please check the paper for more details.