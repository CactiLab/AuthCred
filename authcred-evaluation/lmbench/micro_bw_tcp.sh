/lmbench/bin/bw_tcp -s
for i in {1..20}; do
    echo "running loop #$i"
    taskset -c 4-7 /lmbench/bin/bw_tcp localhost
    echo ""
done
/lmbench/bin/bw_tcp -S localhost
