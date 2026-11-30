/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* stack_guard_bad.c — a deliberate stack overflow: 64 KiB per frame.
 * The file is excluded from -Werror and from the strict check: it demonstrates
 * SIGSEGV on the guard page rather than a correct program. */

#include <stdint.h>
#include <stdio.h>

static void descend(uint32_t depth)
{
    volatile uint8_t page[65536];

    page[0] = (uint8_t)depth;
    page[65535] = (uint8_t)(depth + 1);

    if (depth % 16u == 0u) {
        fprintf(stderr, "depth = %u, frame = %p\n", (unsigned)depth, (void *)&page[0]);
    }

    descend(depth + 1);
}

int main(void)
{
    descend(0);

    return 0;
}
