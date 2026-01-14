# Evaulation

## Microbenchmark

We added more system call test cases in the `lat_syscall.c` file, and this file is included.
LMBench can be downloaded from https://github.com/intel/lmbench.
We used P-cores (4-7) to run the benchmark.

### Test Cases
You can use any files for `./lmbench/bin/sample.txt`.
```shell
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 null
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 read
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 write
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 stat
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 open
taskset -c 4-7 ./lmbench/bin/lat_select -N 1 file
taskset -c 4-7 ./lmbench/bin/lat_sig -N 1 install ./lmbench/bin/sample.txt
taskset -c 4-7 ./lmbench/bin/lat_sig -N 1 catch ./lmbench/bin/sample.txt
taskset -c 4-7 ./lmbench/bin/lat_unix -N 1
taskset -c 4-7 ./lmbench/bin/lat_proc -N 1 fork
taskset -c 4-7 ./lmbench/bin/lat_proc -N 1 exec
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 getuid
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 getgid
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 geteuid
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 getegid
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 setuid
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 setgid
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 capget
taskset -c 4-7 ./lmbench/bin/lat_syscall -N 1 capset
taskset -c 4-7 ./lmbench/bin/bw_tcp -S 1
taskset -c 4-7 ./lmbench/bin/bw_pipe -N 1
taskset -c 4-7 ./lmbench/bin/bw_mmap_rd -N 1 128m open2close ./lmbench/bin/sample.txt
taskset -c 4-7 ./lmbench/bin/bw_file_rd -N 1 128m open2close ./lmbench/bin/sample.txt
taskset -c 4-7 ./lmbench/bin/bw_mem -N 1 1024 rd
taskset -c 4-7 ./lmbench/bin/bw_unix -N 1
```

## Microbenchmark

### Phoronix
We used `phoronix-test-suite-10.8.4`.
Go to the instllation directory and run the `phoronix-test-suite` program.

Please install tests first using the command:
```shell
./phoronix-test-suite install <test_case>
# for example, ./phoronix-test-suite install pts/build-php
```
To run a test case:
```shell
./phoronix-test-suite run <test_case>
# for example, ./phoronix-test-suite run pts/build-php
```
Some test cases require you to select options, follow the instruction after the `#` sign in the test cases list.

Test cases:
```
pts/build-php
pts/c-ray       # 1080
pts/cyclictest
pts/encode-flac
pts/encode-mp3
pts/fhourstones
pts/git
pts/hadoop      # create 20 100000
pts/hackbench   # 1 process
pts/java-jmh
pts/luajit      # composite
pts/nginx
pts/openssl     # Chacha20
pts/pgbench     # select 1 1, read & write
pts/phpbench
pts/compress-pbzip2
pts/polybench-c # matrix
pts/pybench
pts/schbench    # select 1 1 1
system/sqlite
pts/stress-ng   # cpu test
```

### NBench
We used `nbench-2.2.3`.

### Apache httpd
We used `httpd-2.4.66`.

#### Compile
```shell
tar -xvf httpd-2.4.66.tar.gz
cd httpd-2.4.66
./configure \
    --prefix=/usr/local/apache2 \
    --enable-so \
    --enable-ssl \
    --with-mpm=event \
    --with-pcre=/usr/bin/pcre2-config
make
sudo make install
```

#### Setup
```shell
sudo /usr/local/apache2/bin/apachectl start # start the Apache server
sudo /usr/local/apache2/bin/apachectl stop  # stop the Apache server

# Go to your Apache document root
cd /usr/local/apache2/htdocs/
# Create a 1KB file
sudo dd if=/dev/urandom of=1kb.bin bs=1K count=1
# Create a 10KB file
sudo dd if=/dev/urandom of=10kb.bin bs=1K count=10
# Create a 1000KB file
sudo dd if=/dev/urandom of=1000kb.bin bs=1K count=1000
```

#### Run the evaluation
```shell
sudo /usr/local/apache2/bin/apachectl start # start the Apache server
/usr/local/apache2/bin/ab -n 500 -c 10 http://127.0.0.1/1kb.bin
/usr/local/apache2/bin/ab -n 500 -c 10 http://127.0.0.1/10kb.bin
/usr/local/apache2/bin/ab -n 500 -c 10 http://127.0.0.1/1000kb.bin
/usr/local/apache2/bin/ab -n 1000 -c 10 http://127.0.0.1/1kb.bin
/usr/local/apache2/bin/ab -n 1000 -c 10 http://127.0.0.1/10kb.bin
/usr/local/apache2/bin/ab -n 1000 -c 10 http://127.0.0.1/1000kb.bin
```
