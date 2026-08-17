 /lmbench/bin/bw_tcp -s
for i in {1..5}; do
    echo "running loop #$i"
    taskset -c 4-7 /lmbench/bin/bw_mmap_rd -N 100 128m open2close sample_file_path
    echo "-----"
    taskset -c 4-7 /lmbench/bin/bw_tcp localhost
    echo "-----"
    taskset -c 4-7 /lmbench/bin/bw_file_rd -N 100 128m open2close sample_file_path
    echo "-----"
    taskset -c 4-7 /lmbench/bin/bw_mem -N 100 1024 rd
    echo "-----"
    taskset -c 4-7 /lmbench/bin/bw_unix -N 100
    echo "-----"
    taskset -c 4-7 /lmbench/bin/bw_pipe -N 100
    echo ""
done
 /lmbench/bin/bw_tcp -S localhost
