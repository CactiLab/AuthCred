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

#define MAX_ATTEMPTS 65535

static void pin_to_cpu0(void)
{
	cpu_set_t set;
	CPU_ZERO(&set);
	CPU_SET(0, &set);
	if (sched_setaffinity(0, sizeof(set), &set) != 0) {
		perror("sched_setaffinity");
		exit(1);
	}
}

static void pin_to_cpu1(void)
{
	cpu_set_t set;
	CPU_ZERO(&set);
	CPU_SET(1, &set);
	if (sched_setaffinity(0, sizeof(set), &set) != 0) {
		perror("sched_setaffinity");
		exit(1);
	}
}

int main(void)
{
	pid_t pid;
	int status;

	if (geteuid() != 0) {
		fprintf(stderr, "Run this harness as root.\n");
		return 1;
	}

	/* Pin parent and all children to CPU 0 to share the same SLUB per-CPU freelist */
	pin_to_cpu0();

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
		if (i % 2048 == 0) {
			printf("Attempts #%d\n", i);
		}
		pid = fork();
		if (pid == 0) {
			/* Drop to UID 1000; this also allocates a fresh cred from cred_jar */
			if (setresgid(1000, 1000, 1000) != 0 ||
			    setresuid(1000, 1000, 1000) != 0) {
				perror("T2 drop privs");
				_exit(2);
			}

			long ret = syscall(__NR_replay_if_recycled);
			if (ret == 0) {
				printf("[Attempt %d] Recycled BOTH task_struct & cred! Triggering verification...\n", i);
				fflush(stdout);

				/* Trigger a privileged check; AuthCred should detect the replay here */
				int fd = open("/etc/shadow", O_RDONLY);
				if (fd >= 0) {
					printf("ERROR: Replay succeeded! /etc/shadow opened.\n");
					close(fd);
					_exit(3);
				}
				printf("Protected or denied (errno=%d)\n", errno);
				_exit(0);
			}
			_exit(1); /* -EAGAIN: addresses did not match */
		}

		waitpid(pid, &status, 0);
		if (WIFSIGNALED(status)) {
			printf("[Attempt %d] T2 killed by signal %d (AuthCred detected replay!)\n",
			       i, WTERMSIG(status));
			return 0;
		}
		if (WIFEXITED(status) && WEXITSTATUS(status) == 0) {
			printf("[Attempt %d] Test completed.\n", i);
			return 0;
		}
		if (WIFEXITED(status) && WEXITSTATUS(status) == 3) {
			return 1;
		}

		/* Flush RCU before next attempt so failed T2's objects return to SLUB */
		syscall(__NR_wait_rcu_flush);
	}

	fprintf(stderr, "Failed to recycle both addresses within %d attempts.\n", MAX_ATTEMPTS);
	return 1;
}
