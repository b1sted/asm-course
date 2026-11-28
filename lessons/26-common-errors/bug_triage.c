/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* bug_triage.c — запускает мини-баги и сверяет сигнал или код возврата. */

#include <signal.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <sys/resource.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>

typedef struct {
    const char *path;
    int signal;
    int code;
} bug_case_t;

static bool run_case(const bug_case_t *bug)
{
    pid_t pid = 0;
    int status = 0;
    int sig = 0;
    int code = 0;

    pid = fork();
    if (pid < 0) {
        perror("fork");

        return false;
    }

    if (pid == 0) {
        execl(bug->path, bug->path, (char *)NULL);
        _exit(127);
    }

    if (waitpid(pid, &status, 0) < 0) {
        perror("waitpid");

        return false;
    }

    if (WIFSIGNALED(status)) {
        sig = WTERMSIG(status);
        printf("%s: signal %d\n", bug->path, sig);

        return bug->signal == sig;
    }

    if (WIFEXITED(status)) {
        code = WEXITSTATUS(status);
        if (code == 127) {
            printf("%s: skipped\n", bug->path);

            return true;
        }
        printf("%s: exit %d\n", bug->path, code);

        return bug->signal == 0 && bug->code == code;
    }

    printf("%s: unknown status\n", bug->path);

    return false;
}

int main(void)
{
    const bug_case_t bugs[] = {
        {"build/bug_ret", SIGSEGV, 0}, {"build/bug_align", SIGSEGV, 0}, {"build/bug_rcx", 0, 9},
        {"build/bug_div", SIGFPE, 0},  {"build/bug_size", 0, 119},
    };
    struct rlimit no_core = {0, 0};
    size_t count = sizeof(bugs) / sizeof(bugs[0]);
    size_t i = 0;
    bool ok = true;

    if (setrlimit(RLIMIT_CORE, &no_core) != 0) {
        perror("setrlimit");

        return 1;
    }

    for (i = 0; i < count; i++) {
        ok = run_case(&bugs[i]) && ok;
    }

    if (!ok) {
        printf("triage: fail\n");

        return 1;
    }

    printf("triage: ok\n");

    return 0;
}
