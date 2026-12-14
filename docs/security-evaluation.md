# Security Evaluation

This evaluation requires an AuthCred kernel with the fault-injection syscalls for the security evaluation enabled; see the "Compile the AuthCred Kernel with Security Evaluation Testing Syscalls" section in `docs/kernels-for-cve-and-security-eval.md` to compile and install it.

## Fault Injection Syscalls Table 

- 453 sys_uidtozero: set current cred's uid to 0
- 454 sys_gidtozero: set current cred's gid to 0
- 455 sys_euidtozero: set current cred's euid to 0
- 456 sys_egidtozero: set current cred's egid to 0
- 457 sys_fsuidtozero: set current cred's fsuid to 0
- 458 sys_fsgidtozero: set current cred's fsgid to 0
- 459 sys_switchtoinitcred: simulate UAF, change current->cred pointer to a privileged cred, here we use the init_cred
- 460 sys_switchtoinitsac: simulate UAF, change current->sac_cred pointer to a privileged sac, here we use the init_cred's sac
- 461 sys_switchtoinitcredandsac: combine sys_switchtoinitcred and sys_switchtoinitsac
- 462 sys_credcontentinit: simulate A3, change all protected fields in current->cred to another privileged cred's fields, here we use the init_cred
- 463 sys_saccontentinit: simulate A3, change the current sac value to a privileged sac value, here we use the init_cred's sac
- 464 sys_credandsaccontentinit: combine sys_credcontentinit and sys_saccontentinit
- 465 sys_printstackcanary: print current->stack_canary to the kernel ring buffer
- 466 sys_temperstackcanary: change current->stack_canary value
- 467 sys_printaddresses: print task, cred, sac addresses of the current task to the kernel ring buffer
- 468 sys_snapshot_cred: save the current cred fields and task, cred, sac addresses to a global variable
- 469 sys_wait_rcu_flush: call rcu_barrier()
- 470 sys_replay_if_recycled: simulate A4, if the current task has the same task, cred, sac addresses as the saved one (sys_snapshot_cred on a privileged task), perform replay
- 471 sys_simulated_replay_if_recycled: simulate A4, assume the addresses are recycled, calculate the SAC value (should be a mismatch)

## Userspace program Explained

Find the test programs in `security-evaluation/userspace`.
These programs should be compiled and run in the userspace within the security evaluation kernel.

A1. Direct cred structure manipulation

- Compile and run a1.c without root, the uid filed will be modified illegally

A2. cred structure and signature reuse and use-after-free

- Compile and run a2.c without root

A3. cred structure and signature duplication

- Compile and run a3.c without root

A4. cred replay under address recycling

- Check addresses recycle: 
    - Clear the kernel ring buffer (`sudo dmesg -C`)
    - Compile and run canary_print.c, save the kernel ring buffer to a file (`sudo dmesg > the_file_you_name`) (sample_ring_buf.txt is a sample file)
    - Write the file path in check_recycle_from_log.py and run it
    - The results show recycle of task, cred, and sac addresses, and the duplication of the stack_canary values.
- Snapshot a privilege cred for attack later
    - Compile and run a4_limited_forks.c with sudo (you can modify the MAX_ATTEMPTS macro to control how many forks) or compile and run a4_infinite.c that will continuously fork
        - how it works: Run the program with sudo, a privileged task is forked and its cred is snapshot, then the program forks unprivileged tasks, if the addresses of task, cred, and sac recycled (same as the privileged task's addressees), then perform overwrite of the privileged cred fields to the unprivileged cred
    - Compile and run a4_simulated.c with sudo, then check the kernel ring buffer (`sudo dmesg`) to see if there is any sac matches
        - how it works: Run the program with sudo, a privileged task is forked and its cred is snapshot, then the program forks unprivileged tasks. The test syscall pretends that the addresses are recycled (so, only the stack_canary value belongs to the newly forked program), calculate the sac, it should be a mismatch of the calculated sac and the true sac of the privileged task.

A5. Modifier tampering

- Compile and run a5.c, the task's stack_canary will be illegally modified