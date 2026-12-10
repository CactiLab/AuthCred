#define _GNU_SOURCE
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("Test A2 of Authcred, swap both the cred and sac (if applicable) of the current task to task0's cred and sac\n");
    long result = syscall(461);

    if (result == -1) {
        perror("syscall error");
        return 1;
    }

    printf("hack A2 returns %ld\n", result);
    fflush(0);

    uid_t uid;
    uid = getuid();
    printf("uid=%d\n", uid);
    return 0;
}
