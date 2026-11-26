/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* vfs_demo.c — fd -> struct file -> inode: open, write, read, lseek, close. */

#include <errno.h>
#include <fcntl.h>
#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define PAYLOAD "VFS-LAB."
#define PAYLOAD_LEN 8u
#define CHUNK 4u
#define TAIL_OFFSET 6
#define MISSING_PATH "build/vfs_demo.missing"

static int write_all(int fd, const char *buf, size_t len)
{
    size_t done = 0;

    while (done < len) {
        ssize_t n = write(fd, buf + done, len - done);

        if (n < 0) {
            if (errno == EINTR) {
                continue;
            }

            return -1;
        }

        if (n == 0) {
            return -1;
        }

        done += (size_t)n;
    }

    return 0;
}

int main(int argc, char **argv)
{
    const char *path = "build/vfs_demo.dat";
    char buf[16] = {0};
    int fd = -1;
    int saved = 0;
    ssize_t n = 0;
    off_t off = 0;

    if (argc > 1) {
        path = argv[1];
    }

    fd = open(path, O_CREAT | O_TRUNC | O_WRONLY, 0644);
    if (fd < 0) {
        perror("open O_WRONLY");

        return 1;
    }

    printf("open O_WRONLY fd = %d\n", fd);

    if (write_all(fd, PAYLOAD, PAYLOAD_LEN) != 0) {
        perror("write");
        close(fd);

        return 1;
    }

    printf("write = %u bytes\n", (unsigned)PAYLOAD_LEN);

    if (close(fd) != 0) {
        perror("close write");

        return 1;
    }

    fd = -1;

    fd = open(path, O_RDONLY);
    if (fd < 0) {
        perror("open O_RDONLY");

        return 1;
    }

    printf("open O_RDONLY fd = %d\n", fd);

    n = read(fd, buf, CHUNK);
    if (n < 0) {
        perror("read first");
        close(fd);

        return 1;
    }

    printf("read first %u = %zd bytes: %.*s\n", (unsigned)CHUNK, n, (int)n, buf);

    off = lseek(fd, TAIL_OFFSET, SEEK_SET);
    if (off < 0) {
        perror("lseek");
        close(fd);

        return 1;
    }

    printf("lseek SEEK_SET %d = %" PRIdMAX "\n", TAIL_OFFSET, (intmax_t)off);

    memset(buf, 0, sizeof buf);
    n = read(fd, buf, CHUNK);
    if (n < 0) {
        perror("read tail");
        close(fd);

        return 1;
    }

    printf("read tail %u = %zd bytes: %.*s\n", (unsigned)CHUNK, n, (int)n, buf);

    if (close(fd) != 0) {
        perror("close read");

        return 1;
    }

    fd = -1;

    if (unlink(path) != 0) {
        perror("unlink");

        return 1;
    }

    errno = 0;
    fd = open(MISSING_PATH, O_RDONLY);
    if (fd >= 0) {
        close(fd);
        fprintf(stderr, "unexpected open success\n");

        return 1;
    }

    saved = errno;
    printf("errno after missing open = %d (%s)\n", saved, strerror(saved));

    return 0;
}
