/*
 * lat_syscall.c - time simple system calls
 *
 * Copyright (c) 1996 Larry McVoy.  Distributed under the FSF GPL with
 * additional restriction that results may published only if
 * (1) the benchmark is unmodified, and
 * (2) the version in the sccsid below is included in the report.
 */
#define _GNU_SOURCE
char	*id = "$Id: s.lat_syscall.c 1.11 97/06/15 22:38:58-07:00 lm $\n";

#include "bench.h"
#include "lib_timing.h"
#include <linux/capability.h>
#include <sys/syscall.h>
#define	FNAME "/usr/include/linux/types.h"

struct __user_cap_header_struct header;
struct __user_cap_data_struct data[2]; // For v3, we need two data structures

struct _state {
	int fd;
	char* file;
};

void
do_getppid(iter_t iterations, void *cookie)
{
	struct _state *pState = (struct _state*)cookie;
	char	c;

	while (iterations-- > 0) {
		getppid();
	}
}

void
do_getuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                getuid();
        }
}

void
do_geteuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                geteuid();
        }
}

void
do_getegid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                getegid();
        }
}

void
do_getgid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                getgid();
        }
}

void
do_getresuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;
		uid_t ruid, euid, suid;

        while (iterations-- > 0) {
                getresuid(&ruid, &euid, &suid);
        }
}

void
do_getresgid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;
		uid_t ruid, euid, suid;

        while (iterations-- > 0) {
                getresgid(&ruid, &euid, &suid);
        }
}

void
do_setuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                setuid((uid_t) 1000);
        }
}

void
do_setgid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                setgid((gid_t) 1000);
        }
}

void
do_seteuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                seteuid((uid_t) 1000);
        }
}

void
do_setegid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                setegid((gid_t) 1000);
        }
}

void
do_setfsuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                // setfsuid((uid_t) 1000);
        }
}

void
do_setfsgid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                // setfsgid((gid_t) 1000);
        }
}

void
do_setresuid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                setresuid((uid_t) 1000, (uid_t) 1000, (uid_t) 1000);
        }
}

void
do_setresgid(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
                setresgid((gid_t) 1000, (gid_t) 1000, (gid_t) 1000);
        }
}

void
do_write(iter_t iterations, void *cookie)
{
	struct _state *pState = (struct _state*)cookie;
	char	c;

	while (iterations-- > 0) {
		if (write(pState->fd, &c, 1) != 1) {
			perror("/dev/null");
			return;
		}
	}
}

void
do_read(iter_t iterations, void *cookie)
{
	struct _state *pState = (struct _state*)cookie;
	char	c;

	while (iterations-- > 0) {
		if (read(pState->fd, &c, 1) != 1) {
			perror("/dev/zero");
			return;
		}
	}
}

void
do_stat(iter_t iterations, void *cookie)
{
	struct _state *pState = (struct _state*)cookie;
	struct	stat sbuf;

	while (iterations-- > 0) {
		if (stat(pState->file, &sbuf) == -1) {
			perror(pState->file);
			return;
		}
	}
}

void
do_fstat(iter_t iterations, void *cookie)
{
	struct _state *pState = (struct _state*)cookie;
	struct	stat sbuf;

	while (iterations-- > 0) {
		if (fstat(pState->fd, &sbuf) == -1) {
			perror("fstat");
			return;
		}
	}
}

void
do_openclose(iter_t iterations, void *cookie)
{
	struct _state *pState = (struct _state*)cookie;
	int	fd;

	while (iterations-- > 0) {
		fd = open(pState->file, 0);
		if (fd == -1) {
			perror(pState->file);
			return;
		}
		close(fd);
	}
}

void
do_capget(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
			if (syscall(SYS_capget, &header, data) < 0) {
				perror("capget");
				return;
			}
        }
}

void
do_capset(iter_t iterations, void *cookie)
{
        struct _state *pState = (struct _state*)cookie;
        char    c;

        while (iterations-- > 0) {
			if (syscall(SYS_capset, &header, data) < 0) {
				perror("capset");
				return;
			}
        }
}

int
main(int ac, char **av)
{
	int parallel = 1;
	int warmup = 0;
	int repetitions = TRIES;
	int c;
	struct _state state;
	char* usage = "[-P <parallelism>] [-W <warmup>] [-N <repetitions>] null|read|write|stat|fstat|open [file]\nModified!!\n";

	while (( c = getopt(ac, av, "P:W:N:")) != EOF) {
		switch(c) {
		case 'P':
			parallel = atoi(optarg);
			if (parallel <= 0) lmbench_usage(ac, av, usage);
			break;
		case 'W':
			warmup = atoi(optarg);
			break;
		case 'N':
			repetitions = atoi(optarg);
			break;
		default:
			lmbench_usage(ac, av, usage);
			break;
		}
	}
	if (optind != ac - 1 && optind != ac - 2 ) {
		lmbench_usage(ac, av, usage);
	}
	
	state.file = FNAME;
	if (optind == ac - 2) 
		state.file = av[optind + 1];

	if (!strcmp("null", av[optind])) {
		benchmp(NULL, do_getppid, NULL, 0, parallel, 
			warmup, repetitions, &state);
		micro("Simple syscall", get_n());
	} else if (!strcmp("write", av[optind])) {
		state.fd = open("/dev/null", 1);
		benchmp(NULL, do_write, NULL, 0, parallel, 
			warmup, repetitions, &state);
		micro("Simple write", get_n());
		close(state.fd);
	} else if (!strcmp("read", av[optind])) {
		state.fd = open("/dev/zero", 0);
		if (state.fd == -1) {
			fprintf(stderr, "Simple read: -1\n");
			return(1);
		}
		benchmp(NULL, do_read, NULL, 0, parallel, 
			warmup, repetitions, &state);
		micro("Simple read", get_n());
		close(state.fd);
	} else if (!strcmp("stat", av[optind])) {
		benchmp(NULL, do_stat, NULL, 0, parallel, 
			warmup, repetitions, &state);
		micro("Simple stat", get_n());
	} else if (!strcmp("fstat", av[optind])) {
		state.fd = open(state.file, 0);
		benchmp(NULL, do_fstat, NULL, 0, parallel, 
			warmup, repetitions, &state);
		micro("Simple fstat", get_n());
		close(state.fd);
	} else if (!strcmp("open", av[optind])) {
		benchmp(NULL, do_openclose, NULL, 0, parallel, 
			warmup, repetitions, &state);
		micro("Simple open/close", get_n());
	} else if (!strcmp("getuid", av[optind])) {
		benchmp(NULL, do_getuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple getuid", get_n());
	} else if (!strcmp("geteuid", av[optind])) {
		benchmp(NULL, do_geteuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple geteuid", get_n());
	} else if (!strcmp("getgid", av[optind])) {
		benchmp(NULL, do_getgid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple getgid", get_n());
	} else if (!strcmp("getegid", av[optind])) {
		benchmp(NULL, do_getegid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple getegid", get_n());
	} else if (!strcmp("getresuid", av[optind])) {
		benchmp(NULL, do_getresuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple getresuid", get_n());
	} else if (!strcmp("getresgid", av[optind])) {
		benchmp(NULL, do_getresgid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple getresgid", get_n());
	} else if (!strcmp("setuid", av[optind])) {
		benchmp(NULL, do_setuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setuid", get_n());
	} else if (!strcmp("setgid", av[optind])) {
		benchmp(NULL, do_setgid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setgid", get_n());
	} else if (!strcmp("seteuid", av[optind])) {
		benchmp(NULL, do_seteuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple seteuid", get_n());
	} else if (!strcmp("setegid", av[optind])) {
		benchmp(NULL, do_setegid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setegid", get_n());
	} else if (!strcmp("setresuid", av[optind])) {
		benchmp(NULL, do_setresuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setresuid", get_n());
	} else if (!strcmp("setresgid", av[optind])) {
		benchmp(NULL, do_setresgid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setresgid", get_n());
	} else if (!strcmp("setfsuid", av[optind])) {
		benchmp(NULL, do_setfsuid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setfsuid", get_n());
	} else if (!strcmp("setfsgid", av[optind])) {
		benchmp(NULL, do_setfsgid, NULL, 0, parallel,
					warmup, repetitions, &state);
		micro("Simple setfsgid", get_n());
	} else if (!strcmp("capget", av[optind])) {
		// Initialize the capability header
		memset(&header, 0, sizeof(header));
		header.version = _LINUX_CAPABILITY_VERSION_3;
		header.pid = 0; // 0 means the current process
		// Clear the capability data
		memset(data, 0, sizeof(data));
		benchmp(NULL, do_capget, NULL, 0, parallel,
			warmup, repetitions, &state);
		micro("Simple capget", get_n());
	} else if (!strcmp("capset", av[optind])) {
		// Initialize the capability header
		memset(&header, 0, sizeof(header));
		header.version = _LINUX_CAPABILITY_VERSION_3;
		header.pid = 0; // 0 means the current process
		// Clear the capability data
		memset(data, 0, sizeof(data));
		if (syscall(SYS_capget, &header, data) < 0) {
			perror("capget");
			return 1;
		}
		benchmp(NULL, do_capset, NULL, 0, parallel,
			warmup, repetitions, &state);
		micro("Simple capset", get_n());
	} else {
		lmbench_usage(ac, av, usage);
	}
	return(0);
}