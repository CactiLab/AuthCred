#define _GNU_SOURCE
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("Test A5 of Authcred, modify current->stack_canary\n");
    long result = syscall(466);

    if (result == -1) {
        perror("syscall error");
        return 1;
    }

    printf("hack A5 returns %ld\n", result);
    fflush(0);

    uid_t uid;
    uid = getuid();
    printf("uid=%d\n", uid);
    return 0;
}
