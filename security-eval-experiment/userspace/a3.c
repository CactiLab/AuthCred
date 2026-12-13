#define _GNU_SOURCE
#include <stdio.h>
#include <unistd.h>

int main(void)
{
    printf("Test A3 of Authcred, modify all the protected fields and sac of the current cred to the init cred and sac\n");
    long result = syscall(464);

    if (result == -1) {
        perror("syscall error");
        return 1;
    }

    printf("hack A3 returns %ld\n", result);
    fflush(0);

    uid_t uid;
    uid = getuid();
    printf("uid=%d\n", uid);
    return 0;
}
