/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* ub_signed_char_bad.c — deliberate UB: signed char, negative remainder, index.
 *
 * The file is excluded from the strict -Werror/-pedantic flags: it must crash.
 * The table is placed at the start of the second page of the mapping. The first
 * page is closed via mprotect(..., PROT_NONE): this is a kernel system call
 * that blocks any access to the memory page. It serves as a guard barrier so
 * that when the negative index leaves the table, the process immediately
 * crashes with SIGSEGV.
 */

#define _DEFAULT_SOURCE

#include <stdint.h>
#include <stdio.h>
#include <sys/mman.h>
#include <unistd.h>

#define TABLE_SIZE 16
#define GUARD_PAGES 1
#define TABLE_PAGES 1

int32_t table_size = TABLE_SIZE;

int main(void)
{
    const char *key = "\xC3\xA9";
    long page = sysconf(_SC_PAGESIZE);
    size_t span = 0;
    uint8_t *region = NULL;
    int32_t *table = NULL;
    int32_t value = 0;
    int32_t slot = 0;

    if (page <= 0) {
        return 2;
    }

    span = (size_t)page * (GUARD_PAGES + TABLE_PAGES);
    region = mmap(NULL, span, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (region == MAP_FAILED) {
        return 2;
    }

    /* PROT_NONE blocks any access to the page: a guard barrier on the left. */
    if (mprotect(region, (size_t)page * GUARD_PAGES, PROT_NONE) != 0) {
        return 2;
    }

    table = (int32_t *)(void *)(region + (size_t)page * GUARD_PAGES);

    value = (int32_t)key[0] - 'A';
    slot = value % table_size;
    printf("key[0] = %d, value = %d, slot = %d\n", key[0], value, slot);
    fflush(stdout);
    printf("table[%d] = %d\n", slot, table[slot]);

    return 0;
}
