for i in {1..25}; do
    echo "running loop #$i"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 null
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 read
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 write
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 stat
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 open
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_select -N 100 file
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_sig -N 100 install sample_file_path
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_sig -N 100 catch sample_file_path
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_unix -N 100
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_proc -N 100 fork
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_proc -N 100 exec
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 getuid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 getgid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 geteuid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 getegid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 getresuid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 getresgid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 setuid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 setgid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 setresuid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 setresgid
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 capget
    echo "-----"
    taskset -c 4-7 /lmbench/bin/lat_syscall -N 100 capset

    echo ""

done
