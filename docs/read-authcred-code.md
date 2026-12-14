# Read AuthCred Source Code

## Use The Script

The AuthCred source code is in the `authcred-kernel/authcred.patch` patch file.
To get the complete Linux code with AuthCred, apply this patch to the corresponding Linux kernel code (asahi 6.5-14).
You can run the script in `authcred-kernel/read-code.sh`
```shell
cd authcred-kernel
chmod +x ./read-code.sh
./read-code.sh
```
Then, you can see a directory named `linux` in `authcred-kernel`, this is the complete code repo.

## You can also do it step by step

### Clone the Original Code Repo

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
