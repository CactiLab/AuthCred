# Performance Evaluation

This instruction is for running the performance evaluation.

You can find all performance evaluation scripts in the `authcred-evaluation` directory.

The `.sh` scripts are used for running the test, please replace the path and placeholders to your own path.
Please also replace the testing programs with the correct paths, such as `/lmbench/bin/lat_syscall`.

The Python analyzers deals with the printing data of running.

The `raw` directories are raw data in the Evaluation Section.

## Requirements

Please make sure you have the AuthCred kernel and the original 6.5-14 kernel installed.
See `docs/run-authcred.md` and `docs/build-original-kernel.md` for details.

## lmbench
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
Replace this file.

```shell
cd lmbench
cp authcred-evaluation/lmbench/lat_syscall.c ./src
```

Compile lmbench with `make` at the current `lmbench` directory.
You will find the compiled binary in the `lmbench/bin` directory

Please also note down the absolute path of lmbench, you need it when running the benchmark.

## nbench
Version: 2.2.3

Download at:
http://www.math.utah.edu/~mayer/linux/nbench-byte-2.2.3.tar.gz

## apache httpd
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
It is included in the script.

If you need to manually turn the service on and off:

```shell
sudo /usr/local/apache2/bin/apachectl start # start the Apache server
sudo /usr/local/apache2/bin/apachectl stop  # stop the Apache server
```

## phoronix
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

Run one test case with the following command (use the example of build-php):

```shell
./phoronix-test-suite test pts/build-php
```

Results will be printed on the terminal and saved in `~/.phoronix-test-suite/test-results`.

## io_uring

If you don't have ```fio``` installed, you can either donwload it from a package manager like pacman or compile it from the source.
Make sure you can run ```fio``` directly from your terminal.

We compiled using this repo: https://github.com/axboe/fio.git (commit hash: c76c61b0fbe1b90a7886b8790805cf9903285074)

Please configure your pathes to make sure the `fio` command is in your PATH environment varaible.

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