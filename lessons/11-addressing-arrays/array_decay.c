/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* array_decay.c — in C99 an int32_t a[1000] parameter is a pointer; &buf is an address. */

#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#define COUNT 1000u

int32_t sum_array(int32_t a[COUNT], size_t n)
{
    int32_t total = 0;
    size_t i = 0;

    for (i = 0; i < n; i++) {
        total += a[i];
    }

    return total;
}

int32_t sum_pointer(const int32_t *a, size_t n)
{
    int32_t total = 0;
    size_t i = 0;

    for (i = 0; i < n; i++) {
        total += a[i];
    }

    return total;
}

int main(void)
{
    static int32_t buf[COUNT];
    size_t i = 0;

    for (i = 0; i < COUNT; i++) {
        buf[i] = (int32_t)i;
    }

    printf("sizeof buf = %zu\n", sizeof buf);
    printf("sizeof &buf = %zu\n", sizeof &buf);
    printf("sizeof &buf[0] = %zu\n", sizeof &buf[0]);
    printf("sum_array = %" PRId32 "\n", sum_array(buf, COUNT));
    printf("sum_pointer = %" PRId32 "\n", sum_pointer(buf, COUNT));

    return 0;
}
