# AuthCred

This repository contains the research artifact accompanying the following paper.

AUTHCRED: Authenticated Protection of Linux Task Credentials

```bib
@inproceedings{liu2027authcred,
  title = {{AuthCred}: Authenticated Protection of Linux Task Credentials},
  author = {Liu, Gaoxiang and Walls, Robert and Criswell, John and Zhao, Ziming},
  booktitle = {{USENIX Security Symposium}},
  year = {2027},
  publisher = {USENIX},
}
```

## Artifact Overview

### Index

This artifact contains:

- `docs`: All documentation related to this artifact
- `authcred-implementation`: The implementation code of AuthCred, including kernel configurations
    - `authcred.patch`: This is the `git diff` file based on the Asahi Linux 6.5-14
- `authcred-evaluation`: Performance evaluation scripts, and evaluation results analyzers
- `original-6-5-14-kernel`: The kernel configurations for the original 6.5-14 Asahi Linux kernel
- `cve-2023-2163-experiment`: The PoC exploit of CVE-2023-2163 and the kernel configurations for replicating this CVE
- `security-eval-experiment`: Security evaluation for A1-A5 (in the paper), including the kernel configurations
    - `userspace`: Userspace test programs
  
### Mapping Artifacts to the Paper
- AuthCred implementation (Section 5): `authcred-implementation/authcred.patch`
- Security evaluation (Sec6.1 Effectiveness of AuthCred): `security-eval-experiment/userspace` and `cve-2023-2163-experiment/cve-2023-2163`
- Performance evaluation (Section 6.2 and Section 6.3)
  - Table 1 and Table 2: `authcred-evaluation/lmbench/raw/lat`
  - Table 3: `authcred-evaluation/lmbench/raw/bw` and `authcred-evaluation/lmbench/raw/bw_tcp`
    - For the bandwidth benchmark, AuthCred evaluation has 20 samples as is stated in the paper; the baseline has 17 or 16 samples except for the tcp test. We will run the evaluation again with 20 samples and update the data in the final version of the paper and the artifact.
  - Table 4: `authcred-evaluation/nbench/raw`
  - Table 5: `authcred-evaluation/httpd/raw`
  - Table 6: `authcred-evaluation/phoronix/raw`
  - Table 7: `authcred-evaluation/iouring/raw`

## Hardware and Software Requirements

The experiments reported in the paper were conducted on
an Apple MacBook Air (M1, 2020) running Asahi Linux 6.5-14.

Access to compatible Apple Silicon hardware is required
to run the kernel-based experiments.

Inspecting the source code and analyzing the archived
performance measurements do not require Apple Silicon
hardware.

## Getting Started

Please read this section and read corresponding documentations before getting started.

### Build and Run AuthCred

Read `docs/run-authcred.md` and follow the instructions to install the AuthCred kernel.

### Read AuthCred Source Code

Read `docs/read-authcred-code.md` and follow the instructions to install the AuthCred kernel.

### Replicate `CVE-2023-2163`

**Disclaimer**: We did not develop a new exploit, CVE-2023-2163 is well-documented and has the upstream fix.
You can find the POC exploit from Google security research GitHub repo (https://github.com/google/security-research/tree/master/pocs/linux/cve-2023-2163).
Use the exploit as well as our porting at your own risk.

#### Build The kernels

Please read `docs/read-authcred-code.md` before proceeding.

You need to build and install two kernels for this experiment, read the Compile Kernels with The Vulnerability for `CVE-2023-2163` Section in `docs/kernels-for-cve-and-security-eval.md`.

#### Replicate The CVE

Read `docs/replicate-cve.md` and follow the steps in the two kernels you just compiled and installed.

### Security Evaluation

Read `docs/security-evaluation.md` and follow the instructions.

### Performance Evaluation

To run the performance evaluation benchmarks, read instructions in `docs/performance-evaluation.md`.

### Verify Reported Performance Results

To check performance evaluation results reported in the paper, follow the instructions in `docs/performance-res-check.md`.