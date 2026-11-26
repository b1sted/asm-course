/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* cpu_features.c — печатает матрицу ISA по CPUID и XCR0 и проверяет инварианты. */

#include <inttypes.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

void asm_cpuid_leaf(uint32_t leaf, uint32_t subleaf, uint32_t out[4]);
uint64_t asm_xgetbv0(void);

typedef struct {
    uint32_t eax;
    uint32_t ebx;
    uint32_t ecx;
    uint32_t edx;
} cpuid_result_t;

typedef struct {
    bool sse2;
    bool sse3;
    bool ssse3;
    bool sse41;
    bool sse42;
    bool popcnt;
    bool osxsave;
    bool avx;
    bool fma;
    bool movbe;
    bool bmi1;
    bool avx2;
    bool bmi2;
    bool lzcnt;
    bool avx512f;
    bool avx512bw;
    bool avx512cd;
    bool avx512dq;
    bool avx512vl;
    bool avx512ifma;
    bool avx512vbmi;
    bool avx512vnni;
    bool avx512bitalg;
    bool avx512vpopcntdq;
} feature_bits_t;

static cpuid_result_t cpuid_leaf(uint32_t leaf, uint32_t subleaf)
{
    cpuid_result_t result = {0, 0, 0, 0};
    uint32_t out[4] = {0, 0, 0, 0};

    asm_cpuid_leaf(leaf, subleaf, out);
    result.eax = out[0];
    result.ebx = out[1];
    result.ecx = out[2];
    result.edx = out[3];

    return result;
}

static bool bit_set(uint32_t value, unsigned bit)
{
    return ((value >> bit) & 1U) != 0;
}

static const char *yes_no(bool value)
{
    if (value) {
        return "yes";
    }

    return "no";
}

static const char *isa_level(const feature_bits_t *f, uint64_t xcr0)
{
    bool v2 = f->sse3 && f->ssse3 && f->sse41 && f->sse42 && f->popcnt;
    bool v3 = v2 && f->avx && f->avx2 && f->bmi1 && f->bmi2 && f->fma && f->movbe && f->lzcnt &&
              f->osxsave && (xcr0 & 0x6U) == 0x6U;
    bool v4 = v3 && f->avx512f && f->avx512bw && f->avx512cd && f->avx512dq && f->avx512vl &&
              (xcr0 & 0xE6U) == 0xE6U;

    if (v4) {
        return "x86-64-v4";
    }

    if (v3) {
        return "x86-64-v3";
    }

    if (v2) {
        return "x86-64-v2";
    }

    return "x86-64-v1";
}

int main(void)
{
    cpuid_result_t leaf0 = cpuid_leaf(0, 0);
    cpuid_result_t leaf1 = cpuid_leaf(1, 0);
    cpuid_result_t leaf7 = cpuid_leaf(7, 0);
    cpuid_result_t ext1 = cpuid_leaf(0x80000001U, 0);
    feature_bits_t f = {0};
    uint64_t xcr0 = 0;
    uint32_t base_family = 0;
    uint32_t base_model = 0;
    uint32_t ext_family = 0;
    uint32_t ext_model = 0;
    uint32_t family = 0;
    uint32_t model = 0;
    char vendor[13] = {0};
    bool ok = true;

    memcpy(vendor, &leaf0.ebx, 4);
    memcpy(vendor + 4, &leaf0.edx, 4);
    memcpy(vendor + 8, &leaf0.ecx, 4);

    f.sse2 = bit_set(leaf1.edx, 26);
    f.sse3 = bit_set(leaf1.ecx, 0);
    f.ssse3 = bit_set(leaf1.ecx, 9);
    f.fma = bit_set(leaf1.ecx, 12);
    f.sse41 = bit_set(leaf1.ecx, 19);
    f.sse42 = bit_set(leaf1.ecx, 20);
    f.movbe = bit_set(leaf1.ecx, 22);
    f.popcnt = bit_set(leaf1.ecx, 23);
    f.osxsave = bit_set(leaf1.ecx, 27);
    f.avx = bit_set(leaf1.ecx, 28);
    f.bmi1 = bit_set(leaf7.ebx, 3);
    f.avx2 = bit_set(leaf7.ebx, 5);
    f.bmi2 = bit_set(leaf7.ebx, 8);
    f.avx512f = bit_set(leaf7.ebx, 16);
    f.avx512dq = bit_set(leaf7.ebx, 17);
    f.avx512cd = bit_set(leaf7.ebx, 28);
    f.avx512bw = bit_set(leaf7.ebx, 30);
    f.avx512vl = bit_set(leaf7.ebx, 31);
    f.avx512ifma = bit_set(leaf7.ebx, 21);
    f.avx512vbmi = bit_set(leaf7.ecx, 1);
    f.avx512vnni = bit_set(leaf7.ecx, 11);
    f.avx512bitalg = bit_set(leaf7.ecx, 12);
    f.avx512vpopcntdq = bit_set(leaf7.ecx, 14);
    f.lzcnt = bit_set(ext1.ecx, 5);

    if (f.osxsave) {
        xcr0 = asm_xgetbv0();
    }

    base_family = (leaf1.eax >> 8) & 0xFU;
    base_model = (leaf1.eax >> 4) & 0xFU;
    ext_family = (leaf1.eax >> 20) & 0xFFU;
    ext_model = (leaf1.eax >> 16) & 0xFU;
    family = base_family;
    model = base_model;
    if (base_family == 0xFU) {
        family = base_family + ext_family;
    }

    if (base_family == 0x6U || base_family == 0xFU) {
        model = base_model + (ext_model << 4);
    }

    printf("vendor: %s\n", vendor);
    printf("max_leaf: 0x%08" PRIX32 "\n", leaf0.eax);
    printf("family: %" PRIu32 " model: %" PRIu32 " stepping: %" PRIu32 "\n", family, model,
           leaf1.eax & 0xFU);
    printf("sse2: %s\n", yes_no(f.sse2));
    printf("avx: %s\n", yes_no(f.avx));
    printf("avx2: %s\n", yes_no(f.avx2));
    printf("avx512f: %s\n", yes_no(f.avx512f));
    printf("avx512ifma: %s\n", yes_no(f.avx512ifma));
    printf("avx512vbmi: %s\n", yes_no(f.avx512vbmi));
    printf("avx512vnni: %s\n", yes_no(f.avx512vnni));
    printf("avx512bitalg: %s\n", yes_no(f.avx512bitalg));
    printf("avx512vpopcntdq: %s\n", yes_no(f.avx512vpopcntdq));
    printf("bmi1: %s\n", yes_no(f.bmi1));
    printf("bmi2: %s\n", yes_no(f.bmi2));
    printf("xcr0: 0x%016" PRIX64 "\n", xcr0);
    printf("level: %s\n", isa_level(&f, xcr0));

    if (leaf0.eax < 1) {
        printf("cpu_features: cpuid leaf 1 unavailable\n");
        ok = false;
    }

    if (!f.sse2) {
        printf("cpu_features: sse2 missing\n");
        ok = false;
    }

    if (f.osxsave && (xcr0 & 0x1U) == 0) {
        printf("cpu_features: xcr0 x87 state is off\n");
        ok = false;
    }

    if (f.avx && (xcr0 & 0x6U) != 0x6U) {
        printf("cpu_features: avx advertised but xcr0 mask is 0x%016" PRIX64 "\n", xcr0);
        ok = false;
    }

    if (f.avx512f && (xcr0 & 0xE6U) != 0xE6U) {
        printf("cpu_features: avx512f advertised but xcr0 mask is 0x%016" PRIX64 "\n", xcr0);
        ok = false;
    }

    if ((f.avx512ifma || f.avx512vbmi || f.avx512vnni || f.avx512bitalg || f.avx512vpopcntdq) &&
        !f.avx512f) {
        printf("cpu_features: avx512 extension without avx512f\n");
        ok = false;
    }

    if (!ok) {
        printf("cpu_features: fail\n");

        return 1;
    }

    printf("cpu_features: ok\n");

    return 0;
}
