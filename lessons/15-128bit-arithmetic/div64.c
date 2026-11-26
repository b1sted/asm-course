/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* div64.c — C99-стенд: 128-битное произведение и деление из mul128.asm. */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

uint64_t asm_mul_u64(uint64_t a, uint64_t b, uint64_t *hi);
uint64_t asm_divmod_u64(uint64_t hi, uint64_t lo, uint64_t d, uint64_t *rem);
int64_t asm_div_signed(int64_t a, int64_t b);

#define CHECK_COUNT 10

static int failures = 0;

static void check_u64(const char *name, uint64_t got, uint64_t want)
{
    if (got != want) {
        printf("%s: got %" PRIu64 ", want %" PRIu64 "\n", name, got, want);

        failures++;
    }
}

static void check_i64(const char *name, int64_t got, int64_t want)
{
    if (got != want) {
        printf("%s: got %" PRId64 ", want %" PRId64 "\n", name, got, want);

        failures++;
    }
}

int main(void)
{
    uint64_t hi = 0;
    uint64_t lo = 0;
    uint64_t rem = 0;

    lo = asm_mul_u64(UINT64_MAX, 2, &hi);
    printf("mul max*2: hi = 0x%" PRIx64 ", lo = 0x%" PRIx64 "\n", hi, lo);
    check_u64("mul max*2 hi", hi, 1);
    check_u64("mul max*2 lo", lo, UINT64_MAX - 1);

    lo = asm_mul_u64(UINT64_MAX, UINT64_MAX, &hi);
    printf("mul max*max: hi = 0x%" PRIx64 ", lo = 0x%" PRIx64 "\n", hi, lo);
    check_u64("mul max*max hi", hi, UINT64_MAX - 1);
    check_u64("mul max*max lo", lo, 1);

    lo = asm_divmod_u64(1, 0, 10, &rem);
    printf("divmod 2^64 / 10: q = %" PRIu64 ", rem = %" PRIu64 "\n", lo, rem);
    check_u64("divmod 2^64 / 10", lo, UINT64_C(1844674407370955161));
    check_u64("divmod 2^64 rem", rem, 6);

    lo = asm_divmod_u64(0, 100, 7, &rem);
    printf("divmod 100 / 7: q = %" PRIu64 ", rem = %" PRIu64 "\n", lo, rem);
    check_u64("divmod 100 / 7", lo, 14);

    printf("signed -7 / 2 = %" PRId64 "\n", asm_div_signed(-7, 2));
    printf("signed 7 / -2 = %" PRId64 "\n", asm_div_signed(7, -2));
    printf("signed -8 / -2 = %" PRId64 "\n", asm_div_signed(-8, -2));
    check_i64("signed -7 / 2", asm_div_signed(-7, 2), -3);
    check_i64("signed 7 / -2", asm_div_signed(7, -2), -3);
    check_i64("signed -8 / -2", asm_div_signed(-8, -2), 4);

    if (failures != 0) {
        printf("div64: %d of %d checks failed\n", failures, CHECK_COUNT);

        return 1;
    }

    printf("div64: %d checks OK\n", CHECK_COUNT);

    return 0;
}
