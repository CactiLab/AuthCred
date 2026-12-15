# AuthCred: Authenticated Protection of Linux Task Credentials

This repository contains the research artifact for the paper "AuthCred: Authenticated Protection of Linux Task Credentials," which will appear at the USENIX Security Symposium 2027.

## About the Paper

Linux task credentials determine process privileges and are a frequent target of privilege-escalation exploits. AuthCred enforces authenticated integrity on credentials: it computes a structure authentication code (SAC) over each credential with the ARM Pointer Authentication instruction `PACGA`, binds it to the referencing task, and validates it before every access. Implemented in the Asahi Linux kernel on Apple Silicon, AuthCred detects real-world credential-corruption exploits such as CVE-2023-2163 with 13.65% overhead on LMbench latency tests and negligible end-to-end overhead on application benchmarks.

## About This Repository

This artifact contains the AuthCred kernel patch and configurations, the baseline kernel configurations, the CVE-2023-2163 exploit experiment, the security evaluation programs, and the performance benchmark scripts with the raw measurements reported in the paper. The sections below describe the repository layout, map each component to the paper, and point to step-by-step instructions in `docs/`.

## Citation

If you use AuthCred or this artifact in your research, please cite our paper:

```bib
@inproceedings{liu2027authcred,
  title = {{AuthCred}: Authenticated Protection of Linux Task Credentials},
  author = {Liu, Gaoxiang and Criswell, John and Walls, Robert J. and Zhao, Ziming},
  booktitle = {{USENIX Security Symposium}},
  year = {2027},
  publisher = {USENIX},
}
```

## Artifact Overview

### Index

This artifact contains:

- `docs`: All documentation for this artifact
- `authcred-kernel`: The AuthCred implementation, including kernel configurations
    - `authcred.patch`: The `git diff` of AuthCred against the Asahi Linux 6.5-14 kernel (tag [`asahi-6.5-14`](https://github.com/AsahiLinux/linux/tree/asahi-6.5-14), commit [`f159fe3bd698c08338848acd148fb1bc54ab88d4`](https://github.com/AsahiLinux/linux/commit/f159fe3bd698c08338848acd148fb1bc54ab88d4))
- `performance-evaluation`: Performance evaluation scripts and result analyzers
- `asahi-6.5-14-baseline`: The `PKGBUILD` and kernel configuration for the unmodified Asahi Linux 6.5-14 kernel (same tag and commit as above), which is the baseline for the performance evaluation
- `cve-2023-2163`: The PoC exploit of CVE-2023-2163 and the kernel configurations for replicating this CVE
- `security-evaluation`: Security evaluation for A1–A5 in the paper, including the kernel configurations
    - `userspace`: Userspace test programs

### Mapping Artifacts to the Paper

- AuthCred implementation (Section 5): `authcred-kernel/authcred.patch`
- Security evaluation (Section 6.1, Effectiveness of AuthCred): `security-evaluation/userspace` and `cve-2023-2163/exploit`
- Performance evaluation (Sections 6.2–6.4)
  - Table 1 and Table 2: `performance-evaluation/lmbench/raw/lat`
  - Table 3: `performance-evaluation/lmbench/raw/bw` and `performance-evaluation/lmbench/raw/bw_tcp`
    - For the bandwidth benchmark, the AuthCred evaluation has 20 samples, as stated in the paper; the baseline has 17 or 16 samples except for the TCP test. We will run the evaluation again with 20 samples and update the data in the final version of the paper and the artifact.
  - Table 4: `performance-evaluation/nbench/raw`
  - Table 5: `performance-evaluation/httpd/raw`
  - Table 6: `performance-evaluation/phoronix/raw`
    - We will fix several transcript errors in the final version of the paper.
  - Table 7: `performance-evaluation/iouring/raw`

## Hardware and Software Requirements

The experiments reported in the paper were conducted on an Apple MacBook Air (M1, 2020) running Asahi Linux 6.5-14.

Access to compatible Apple Silicon hardware is required to run the kernel-based experiments.

Inspecting the source code and analyzing the archived performance measurements do not require Apple Silicon hardware.

## Getting Started

Please read this section and the corresponding documentation before getting started. Each experiment runs on its own kernel build; the table below lists the kernels each experiment needs.

| Experiment | Kernels to build and install |
|---|---|
| Performance evaluation | The AuthCred kernel and the original Asahi Linux 6.5-14 kernel (baseline) |
| CVE-2023-2163 replication | The AuthCred kernel and the original kernel, both with the CVE-2023-2163 vulnerability reintroduced |
| Security evaluation (A1–A5) | The AuthCred kernel with the fault-injection test syscalls |

### Quick Start (Use Script to Build Kernels Automatically)

We recommend to use the scripts in `setup-scripts` to set up the environment and install kernels on your Mac device.

Please first run `setup-scripts/setup-environment.sh`

```bash
cd setup-scripts
./setup-environment.sh
```

Follow the prompt, if you are required to install m1n1, run

```bash
./setup-environment.sh --build-m1n1
```
or
```bash
./setup-environment.sh --install-m1n1
```

If you install m1n1, reboot your computer.

Next, compile and install kernels.

- Original 6.5-14 kernel: `setup-scripts/build-ori.sh`
- AuthCred Kernel: `setup-scripts/build-authcred.sh`
- Original kernel with CVE vulnerability: `setup-scripts/build-cve-ori.sh`
- Authcred Kernel with CVE vulnerability: `setup-scripts/build-cve-authcred.sh`
- Security evaluation kernel: `setup-scripts/build-sec-eval.sh`

You can run them one by one, or keep reading and only execute a script when you need it.
After installing, you can delete the ~/authcred-build/build.* directories to free up space if the space is not enough for building.

### Manually Build Kernels

**Only try this if you fail to use scripts to build the kernels.**

#### Build the Original Kernel

Read `docs/build-original-kernel.md` and follow the instructions to build the unmodified Asahi Linux 6.5-14 kernel, which serves as the baseline for the performance evaluation.

#### Build and Run AuthCred

Read `docs/run-authcred.md` and follow the instructions to install the AuthCred kernel.

#### Kernels for CVE Testing and Security Evaluation

The following subsections will direct you to manually build these kernels.


### Obtain the AuthCred Source Code

The AuthCred implementation is distributed as a patch against Asahi Linux 6.5-14. To browse it in the context of the full kernel tree, follow `docs/obtain-authcred-source.md` to download the kernel and apply the patch.

### Replicate `CVE-2023-2163`

**Disclaimer**: We did not develop a new exploit; CVE-2023-2163 is well documented and has been fixed upstream. You can find the PoC exploit in Google's security-research GitHub repository (https://github.com/google/security-research/tree/master/pocs/linux/cve-2023-2163). Use the exploit and our port of it at your own risk.

#### Build the Kernels

Please read `docs/run-authcred.md` before proceeding.

Asahi Linux 6.5-14 already includes the upstream fix for CVE-2023-2163, so this experiment reintroduces the vulnerability through the `CONFIG_AUTHCRED_TEST_CVE_2023_2163` option and builds two vulnerable kernels: the original Asahi kernel, on which the exploit succeeds, and the AuthCred kernel, on which AuthCred detects the corrupted credential and kills the exploit. Follow the "Compile Kernels with The Vulnerability for `CVE-2023-2163`" section in `docs/kernels-for-cve-and-security-eval.md`.

#### Replicate the CVE

Read `docs/replicate-cve.md` and run the exploit on each of the two kernels you just compiled and installed.

### Security Evaluation

The security evaluation uses an AuthCred kernel with additional fault-injection syscalls that simulate attacks A1–A5. Build and install it by following the "Compile the AuthCred Kernel with Security Evaluation Testing Syscalls" section in `docs/kernels-for-cve-and-security-eval.md`, then read `docs/security-evaluation.md` and follow the instructions.

### Performance Evaluation

The performance evaluation compares AuthCred against the unmodified Asahi Linux 6.5-14 kernel on the same machine, so you need to build and install both kernels: the AuthCred kernel (see [Build and Run AuthCred](#build-and-run-authcred)) and the original kernel (see [Build the Original Kernel](#build-the-original-kernel)). Run each benchmark on both kernels by following the instructions in `docs/performance-evaluation.md`.

### Verify Reported Performance Results

To check the performance evaluation results reported in the paper, follow the instructions in `docs/performance-res-check.md`.