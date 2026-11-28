/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* abi_probe_test.c — проверяет шпаргалку по аргументам, SIB, флагам и callee-saved. */

#include <inttypes.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

int64_t asm_sum6(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f);
int32_t asm_pick_sib(const int32_t *arr, size_t index);
uint64_t asm_flags_probe(int64_t a, int64_t b);
uint64_t asm_callee_saved(uint64_t x);
uint64_t asm_callee_check(uint64_t x);

static bool check(const char *name, uint64_t got, uint64_t want)
{
    if (got == want) {
        printf("%s: %" PRIu64 "\n", name, got);

        return true;
    }

    printf("%s: got %" PRIu64 ", want %" PRIu64 "\n", name, got, want);

    return false;
}

int main(void)
{
    const int32_t arr[4] = {10, 20, 30, 40};
    bool ok = true;

    ok = check("sum6", (uint64_t)asm_sum6(1, 2, 3, 4, 5, 6), 21) && ok;
    ok = check("sib", (uint64_t)asm_pick_sib(arr, 2), 30) && ok;
    ok = check("flags_gt", asm_flags_probe(5, 3), 0) && ok;
    ok = check("flags_less", asm_flags_probe(3, 5), 0x81) && ok;
    ok = check("flags_zero", asm_flags_probe(5, 5), 0x40) && ok;
    ok = check("flags_overflow", asm_flags_probe(INT64_MIN, 1), 0x800) && ok;
    ok = check("callee_saved", asm_callee_saved(0x1000), 0x4333) && ok;

    /* Не изменять формат вывода в stdout: дополнительная строка выводится только при ошибках. */
    if (asm_callee_check(0x1000) != 1) {
        printf("callee_check: rbx/r12/rax not preserved\n");
        ok = false;
    }

    if (!ok) {
        printf("abi: fail\n");

        return 1;
    }

    printf("abi: ok\n");

    return 0;
}
