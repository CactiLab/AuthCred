#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

#define __NR_snapshot_cred      468
#define __NR_wait_rcu_flush     469
#define __NR_replay_if_recycled 470
#define __NR_simulated_replay_if_recycled 471

#define MAX_ATTEMPTS 64


int main(void)
{
	pid_t pid;
	int status;

	if (geteuid() != 0) {
		fprintf(stderr, "Run this harness as root.\n");
		return 1;
	}

	/* Step 1: Spawn privileged task T1, force a fresh cred allocation, snapshot, and exit */
	pid = fork();
	if (pid == 0) {
		/* setresuid() calls prepare_creds() + commit_creds(), allocating a fresh cred */
		if (setresuid(0, 0, 0) != 0) {
			perror("T1 setresuid");
			_exit(1);
		}
		if (syscall(__NR_snapshot_cred) != 0) {
			perror("snapshot_cred");
			_exit(1);
		}
		_exit(0);
	}
	waitpid(pid, &status, 0);

	/* Ensure T1's task_struct and cred are freed via RCU back to SLUB */
	syscall(__NR_wait_rcu_flush);

	/* Step 2: Spawn unprivileged task T2 until it recycles BOTH addresses */
	for (int i = 1; i <= MAX_ATTEMPTS; i++) {
		pid = fork();
		if (pid == 0) {
			/* Drop to UID 1000; this also allocates a fresh cred from cred_jar */
			if (setresgid(1000, 1000, 1000) != 0 ||
			    setresuid(1000, 1000, 1000) != 0) {
				perror("T2 drop privs");
				_exit(2);
			}

			long ret = syscall(__NR_simulated_replay_if_recycled);
			if (ret != 0) {
				perror("A4 simulated failed\n");
				return 1;
			}
			return 0;
		}

		waitpid(pid, &status, 0);

		/* Flush RCU before next attempt so failed T2's objects return to SLUB */
		syscall(__NR_wait_rcu_flush);
	}

	printf("The end\n");

	return 1;
}
