/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* div10_test.c — compares magic multiplication with div and measures their cost. */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <time.h>

#define DIV_ROUNDS 20000000u

uint32_t asm_div10(uint32_t x);
uint32_t asm_div10_hw(uint32_t x);

static volatile uint32_t div_sink = 0;

static uint64_t now_ns(void)
{
    struct timespec ts = {0, 0};

    clock_gettime(CLOCK_MONOTONIC, &ts);

    return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}

static uint32_t next_rand(uint32_t *state)
{
    uint32_t x = *state;

    x ^= x << 13;
    x ^= x >> 17;
    x ^= x << 5;
    *state = x;

    return x;
}

static double time_kernel(uint32_t (*fn)(uint32_t))
{
    uint64_t start = now_ns();
    uint32_t i = 0;

    for (i = 0; i < DIV_ROUNDS; i++) {
        div_sink = fn(i * 2654435761u);
    }

    return (double)(now_ns() - start) / (double)DIV_ROUNDS;
}

int main(void)
{
    uint32_t state = 0xDEADBEEFu;
    uint32_t x = 0;

    for (x = 0; x < 100000000u; x++) {
        if (asm_div10(x) != asm_div10_hw(x) || asm_div10(x) != x / 10u) {
            printf("div10: mismatch at %" PRIu32 "\n", x);

            return 1;
        }
    }

    for (x = 0; x < 1000000u; x++) {
        uint32_t value = next_rand(&state);

        if (asm_div10(value) != asm_div10_hw(value) || asm_div10(value) != value / 10u) {
            printf("div10: mismatch at %" PRIu32 "\n", value);

            return 1;
        }
    }

    printf("div10(123456789) = %" PRIu32 "\n", asm_div10(123456789u));
    printf("magic:  %.2f ns/call\n", time_kernel(asm_div10));
    printf("div:    %.2f ns/call\n", time_kernel(asm_div10_hw));
    printf("div10: ok\n");

    return 0;
}
