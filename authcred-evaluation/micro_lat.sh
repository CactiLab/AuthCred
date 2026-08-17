for i in {1..25}; do
    echo "running loop #$i"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 null
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 read
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 write
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 stat
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 open
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_select -N 100 file
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_sig -N 100 install /home/gao/code-pac-linux-credential/lmbench/bin/sample.txt
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_sig -N 100 catch /home/gao/code-pac-linux-credential/lmbench/bin/sample.txt
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_unix -N 100
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_proc -N 100 fork
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_proc -N 100 exec
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 getuid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 getgid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 geteuid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 getegid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 getresuid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 getresgid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 setuid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 setgid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 setresuid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 setresgid
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 capget
    echo "-----"
    taskset -c 4-7 /home/gao/code-pac-linux-credential/lmbench/bin/lat_syscall -N 100 capset

    echo ""

done
