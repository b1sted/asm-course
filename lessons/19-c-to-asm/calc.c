/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* calc.c — C99 versions of sum and copy: one source for -O0, -O2 and -Os. */

#include <stddef.h>
#include <stdint.h>
#include <string.h>

int64_t calc_sum(const int32_t *arr, size_t len)
{
    int64_t total = 0;
    size_t i = 0;

    for (i = 0; i < len; i++) {
        total += arr[i];
    }

    return total;
}

void calc_copy(uint8_t *dst, const uint8_t *src, size_t len)
{
    memcpy(dst, src, len);
}
