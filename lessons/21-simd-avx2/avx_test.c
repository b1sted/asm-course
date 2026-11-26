/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* avx_test.c — проверка AVX2-ядер, CPUID/XCR0 и выровненных буферов. */

#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define SUM_ELEMS 8
#define BUF_BYTES 1000
#define ALIGN_BYTES 32

int32_t asm_avx_sum8(const int32_t *arr);
int64_t asm_avx_find_byte(const uint8_t *buf, size_t len, uint8_t needle);

static void cpuid_count(uint32_t leaf, uint32_t subleaf, uint32_t *eax, uint32_t *ebx,
                        uint32_t *ecx, uint32_t *edx)
{
    uint32_t a = leaf;
    uint32_t b = 0;
    uint32_t c = subleaf;
    uint32_t d = 0;

    __asm__ volatile("cpuid" : "+a"(a), "=b"(b), "+c"(c), "=d"(d));
    if (eax != NULL) {
        *eax = a;
    }

    if (ebx != NULL) {
        *ebx = b;
    }

    if (ecx != NULL) {
        *ecx = c;
    }

    if (edx != NULL) {
        *edx = d;
    }
}

static uint64_t xgetbv0(void)
{
    uint32_t lo = 0;
    uint32_t hi = 0;

    __asm__ volatile("xgetbv" : "=a"(lo), "=d"(hi) : "c"(0));

    return ((uint64_t)hi << 32) | (uint64_t)lo;
}

static bool cpu_has_avx2(uint64_t *xcr0_out)
{
    uint32_t eax = 0;
    uint32_t ebx = 0;
    uint32_t ecx = 0;
    uint32_t edx = 0;
    uint64_t xcr0 = 0;

    cpuid_count(1, 0, NULL, NULL, &ecx, NULL);
    if ((ecx & (1u << 27)) == 0u || (ecx & (1u << 28)) == 0u) {
        return false;
    }

    xcr0 = xgetbv0();
    if ((xcr0 & 0x6u) != 0x6u) {
        return false;
    }

    cpuid_count(7, 0, &eax, &ebx, &ecx, &edx);
    if (xcr0_out != NULL) {
        *xcr0_out = xcr0;
    }

    (void)eax;
    (void)ecx;
    (void)edx;

    return (ebx & (1u << 5)) != 0u;
}

static int32_t sum_ref(const int32_t *arr)
{
    int32_t sum = 0;
    size_t i = 0;

    for (i = 0; i < SUM_ELEMS; i++) {
        sum += arr[i];
    }

    return sum;
}

int main(void)
{
    int32_t *sum_buf = NULL;
    uint8_t *byte_buf = NULL;
    uint64_t xcr0 = 0;
    uint32_t leaf1_ecx = 0;
    size_t i = 0;
    int64_t hit = -1;

    if (!cpu_has_avx2(&xcr0)) {
        printf("avx2: no\n");
        printf("avx: skipped\n");

        return 77;
    }

    printf("avx2: yes\n");
    printf("xcr0: 0x%" PRIx64 "\n", xcr0);
    cpuid_count(1, 0, NULL, NULL, &leaf1_ecx, NULL);
    printf("fma: %s\n", (leaf1_ecx & (1u << 12)) != 0u ? "yes" : "no");

    if (posix_memalign((void **)&sum_buf, ALIGN_BYTES, SUM_ELEMS * sizeof(*sum_buf)) != 0) {
        fprintf(stderr, "avx_test: posix_memalign failed\n");

        return 1;
    }

    for (i = 0; i < SUM_ELEMS; i++) {
        sum_buf[i] = (int32_t)(i * 3);
    }

    printf("sum8: %" PRId32 " (ref %" PRId32 ")\n", asm_avx_sum8(sum_buf), sum_ref(sum_buf));

    if (posix_memalign((void **)&byte_buf, ALIGN_BYTES, BUF_BYTES) != 0) {
        fprintf(stderr, "avx_test: posix_memalign failed\n");
        free(sum_buf);

        return 1;
    }

    for (i = 0; i < BUF_BYTES; i++) {
        byte_buf[i] = (uint8_t)('a' + (i % 26));
    }

    byte_buf[33] = 0x5A;
    byte_buf[997] = 0x5A;
    hit = asm_avx_find_byte(byte_buf, BUF_BYTES, 0x5A);
    printf("find(0x5A): first %" PRId64 "\n", hit);

    byte_buf[33] = (uint8_t)('a' + (33 % 26));
    hit = asm_avx_find_byte(byte_buf, BUF_BYTES, 0x5A);
    printf("find tail: %" PRId64 "\n", hit);

    hit = asm_avx_find_byte(byte_buf, BUF_BYTES, 0xFF);
    printf("find(0xFF): %" PRId64 "\n", hit);

    hit = asm_avx_find_byte(byte_buf, 0, 0x5A);
    printf("find(len=0): %" PRId64 "\n", hit);

    free(sum_buf);
    free(byte_buf);
    sum_buf = NULL;
    byte_buf = NULL;
    printf("avx: ok\n");

    return 0;
}
