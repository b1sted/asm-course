/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* stack_guard_bad.c — намеренное переполнение стека: 64 KiB на кадр.
 * Файл исключён из -Werror и из строгой проверки: он демонстрирует SIGSEGV
 * на guard page, а не корректную программу. */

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
