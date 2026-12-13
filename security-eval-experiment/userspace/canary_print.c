#define _GNU_SOURCE
#include <stdio.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <stdlib.h>
#include <errno.h>
#include <limits.h>

void print_help(char *prog_name) {
	printf("Usage: %s NUM_OF_FORKS\n", prog_name);
}

int main(int argc, char **argv)
{
	if (argc != 2) {
		print_help(argv[0]);
		exit(0);
	}
	size_t num = atoi(argv[1]);
	for (size_t i = 0; i < num; ++i) {
		pid_t pid = fork();
		if (pid < 0) {
			perror("Fork error\n");
			return 1;
		} else if (pid == 0) {
			// child
			long result = syscall(465);
			if (result == -1) {
				printf("Syscall 465 error\n");
				return 1;
			}
			result = syscall(467);
			if (result == -1) {
				printf("Syscall 467 error\n");
				return 1;
			}
			break;
		}
	}

	return 0;
}
