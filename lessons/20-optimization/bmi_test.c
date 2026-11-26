/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* bmi_test.c — проверка popcnt, tzcnt, blsr и andn на граничных значениях. */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

uint64_t asm_popcount64(uint64_t x);
uint32_t asm_tzcnt64(uint64_t x);
uint64_t asm_blsr(uint64_t x);
uint64_t asm_andn(uint64_t a, uint64_t b);

static uint32_t popcount_ref(uint64_t x)
{
    uint32_t count = 0;

    while (x != 0) {
        count += (uint32_t)(x & 1u);
        x >>= 1;
    }

    return count;
}

int main(void)
{
    const uint64_t samples[] = {0, 1, 2, 0xF0F0F0F0F0F0F0F0ull, ~0ull};
    const size_t count = sizeof(samples) / sizeof(samples[0]);
    size_t i = 0;

    for (i = 0; i < count; i++) {
        if (asm_popcount64(samples[i]) != popcount_ref(samples[i])) {
            printf("popcnt: mismatch for 0x%016" PRIx64 "\n", samples[i]);

            return 1;
        }
    }

    if (asm_tzcnt64(0) != 64u || asm_tzcnt64(0x8000u) != 15u) {
        printf("tzcnt: mismatch\n");

        return 1;
    }

    if (asm_blsr(0) != 0u || asm_blsr(0x0C0u) != 0x080u) {
        printf("blsr: mismatch\n");

        return 1;
    }

    if (asm_andn(0xF0u, 0x0Fu) != 0xF0u || asm_andn(0xFFu, 0xFFu) != 0u) {
        printf("andn: mismatch\n");

        return 1;
    }

    printf("popcnt(0xF0F0F0F0F0F0F0F0) = %" PRIu64 "\n", asm_popcount64(0xF0F0F0F0F0F0F0F0ull));
    printf("tzcnt(0x8000) = %" PRIu32 "\n", asm_tzcnt64(0x8000u));
    printf("bmi: ok\n");

    return 0;
}
