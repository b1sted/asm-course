/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* sum8_test.c — C99-стенд проверяет регистровые и стековые аргументы asm_sum8. */

#include <inttypes.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

int64_t asm_sum8(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f, int64_t g,
                 int64_t h);

static bool check_case(const char *name, int64_t got, int64_t want)
{
    char line[64] = {0};
    int written = 0;

    written =
        snprintf(line, sizeof line, "%s: got %" PRId64 ", want %" PRId64 "\n", name, got, want);
    if (written < 0 || (size_t)written >= sizeof line) {
        return false;
    }

    fputs(line, stdout);

    return got == want;
}

int main(void)
{
    bool ok = true;

    ok = check_case("1..8", asm_sum8(1, 2, 3, 4, 5, 6, 7, 8), 36) && ok;
    ok = check_case("zeros", asm_sum8(0, 0, 0, 0, 0, 0, 0, 0), 0) && ok;
    ok = check_case("negatives", asm_sum8(-1, -2, -3, -4, -5, -6, -7, -8), -36) && ok;
    ok = check_case("stack-heavy", asm_sum8(0, 0, 0, 0, 0, 0, INT64_C(1) << 40, INT64_C(1) << 40),
                    INT64_C(1) << 41) &&
         ok;

    if (!ok) {
        fprintf(stderr, "asm_sum8: mismatch\n");

        return 1;
    }

    printf("asm_sum8: ok\n");

    return 0;
}
