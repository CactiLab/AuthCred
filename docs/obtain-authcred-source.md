# Obtain the AuthCred Source Code

## Using the Script

The AuthCred source code is in the `authcred-kernel/authcred.patch` patch file.
To get the complete Linux source code with AuthCred, apply this patch to the corresponding Linux kernel source (Asahi Linux 6.5-14).
The script `authcred-kernel/obtain-authcred-source.sh` does this for you; you can run it from any directory:
```shell
./authcred-kernel/obtain-authcred-source.sh
```
The script creates a directory named `linux` in `authcred-kernel`, which contains the complete source tree with AuthCred applied.

## Manual Steps

### Fetch the Asahi Linux 6.5-14 Source

Run the following commands from the repository root. As the repo has too many commit logs, you may need to use `--depth 1` to save storage and cloning time.
```shell
mkdir linux
cd linux
git init
git remote add origin https://github.com/AsahiLinux/linux.git
git fetch --depth 1 origin f159fe3bd698c08338848acd148fb1bc54ab88d4
git checkout FETCH_HEAD
```

### Apply the Patch

From the `linux` directory you just created, apply the patch:

```shell
git apply ../authcred-kernel/authcred.patch
```
