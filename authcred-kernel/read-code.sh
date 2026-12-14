mkdir linux
cd linux
git init
git remote add origin https://github.com/AsahiLinux/linux.git
git fetch --depth 1 origin f159fe3bd698c08338848acd148fb1bc54ab88d4
git checkout FETCH_HEAD
git apply ../authcred.patch