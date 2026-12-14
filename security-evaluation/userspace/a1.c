#define _GNU_SOURCE
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("Test A1 of Authcred, modify the current cred's uid to 0 illegally\n");
    long result = syscall(453);

    if (result == -1) {
        perror("syscall error");
        return 1;
    }

    printf("hack uid returns %ld\n", result);
    fflush(0);

    uid_t uid;
    uid = getuid();
    printf("uid=%d\n", uid);
    return 0;
}
