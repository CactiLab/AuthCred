# Read AuthCred Source Code

## Use The Script

The AuthCred source code is in the `authcred-implementation/authcred.patch` patch file.
To get the complete Linux code with AuthCred, apply this patch to the corresponding Linux kernel code (asahi 6.5-14).
You can run the script in `authcred-implementation/read-code.sh`
```shell
cd authcred-implementation
chmod +x ./read-code.sh
./read-code.sh
```
Then, you can see a directory named `linux` in `authcred-implementation`, this is the complete code repo.

## You can alos do it step by step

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
