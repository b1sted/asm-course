/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* main.c — a C99 testbed mixing the hand-written functions from funcs.asm and calc.c. */

#include <inttypes.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

int32_t asm_clamp(int32_t v, int32_t lo, int32_t hi);
int64_t asm_sum_array(const int32_t *arr, size_t len);
int64_t calc_sum(const int32_t *arr, size_t len);
void calc_copy(uint8_t *dst, const uint8_t *src, size_t len);

static bool check_clamp(const char *line, int32_t v, int32_t lo, int32_t hi, int32_t want)
{
    int32_t got = asm_clamp(v, lo, hi);

    printf("clamp(%s) = %" PRId32 "\n", line, got);

    return got == want;
}

static bool check_sum(const int32_t *arr, size_t len, int64_t want)
{
    int64_t from_asm = asm_sum_array(arr, len);
    int64_t from_c = calc_sum(arr, len);
    bool ok = from_asm == want && from_c == want;

    printf("sum asm: %" PRId64 "\n", from_asm);
    printf("sum c:   %" PRId64 "\n", from_c);

    return ok;
}

static bool check_copy(void)
{
    uint8_t src[16] = {0};
    uint8_t dst[16] = {0};
    size_t i = 0;
    bool ok = true;

    for (i = 0; i < sizeof src; i++) {
        src[i] = (uint8_t)i;
    }

    calc_copy(dst, src, sizeof src);
    ok = memcmp(dst, src, sizeof src) == 0;
    printf("copy: %s\n", ok ? "ok" : "bad");

    return ok;
}

int main(void)
{
    static const int32_t data[8] = {1, 2, 3, 4, 5, 6, 7, 8};
    static const int32_t mixed[5] = {-3, 0, 7, -20, 10};
    bool ok = true;

    ok = check_clamp("-5, 0, 10", -5, 0, 10, 0) && ok;
    ok = check_clamp("15, 0, 10", 15, 0, 10, 10) && ok;
    ok = check_clamp("7, 0, 10", 7, 0, 10, 7) && ok;
    ok = check_sum(data, 8, 36) && ok;
    ok = check_sum(mixed, 5, -6) && ok;
    ok = check_copy() && ok;

    if (!ok) {
        fprintf(stderr, "mixed: mismatch\n");

        return 1;
    }

    printf("mixed: ok\n");

    return 0;
}
