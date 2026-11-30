/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* float_sse.c — C99 testbed: binary fractions, comparison and quiet NaN. */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

static uint64_t double_bits(double value)
{
    uint64_t bits = 0;

    memcpy(&bits, &value, sizeof(bits));

    return bits;
}

static uint32_t float_bits(float value)
{
    uint32_t bits = 0;

    memcpy(&bits, &value, sizeof(bits));

    return bits;
}

double test_add(double a, double b)
{
    return a + b;
}

int test_equal(double a, double b)
{
    return a == b;
}

int main(void)
{
    volatile double a = 0.1;
    volatile double b = 0.2;
    volatile double c = 0.3;
    double sum = test_add(a, b);
    uint64_t qnan_bits = UINT64_C(0x7ff8000000000000);
    double qnan = 0.0;

    memcpy(&qnan, &qnan_bits, sizeof(qnan));

    printf("0.1 + 0.2 = %.17g\n", sum);
    printf("0.3       = %.17g\n", c);
    printf("equal: %s\n", test_equal(sum, c) ? "true" : "false");
    printf("double 0.1: 0x%016" PRIx64 "\n", double_bits(0.1));
    printf("float  0.1: 0x%08" PRIx32 "\n", float_bits(0.1f));
    printf("qnan: 0x%016" PRIx64 ", qnan == qnan: %s\n", double_bits(qnan),
           qnan == qnan ? "true" : "false");

    return 0;
}
