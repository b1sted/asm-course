/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* tco_demo.c — хвостовая рекурсия: -O0 оставляет call, -O2 сворачивает в цикл. */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

static uint64_t sum_down(uint64_t n)
{
    if (n == 0) {
        return 0;
    }
    return n + sum_down(n - 1);
}

int main(void)
{
    volatile uint64_t n = 1000000;
    uint64_t total = sum_down(n);

    printf("sum_down(%" PRIu64 ") = %" PRIu64 "\n", n, total);
    return 0;
}
