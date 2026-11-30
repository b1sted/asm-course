/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* bench.c — the cost of a branch and cmov on predictable and unpredictable data. */

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define N_ELEMS (1u << 20)
#define REPEATS 7

int32_t asm_max_branchy(const int32_t *arr, size_t len);
int32_t asm_max_cmov(const int32_t *arr, size_t len);

static volatile int32_t sink = 0;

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

static int32_t compare_i32(const void *lhs, const void *rhs)
{
    int32_t a = *(const int32_t *)lhs;
    int32_t b = *(const int32_t *)rhs;

    if (a < b) {
        return -1;
    }

    if (a > b) {
        return 1;
    }

    return 0;
}

static double bench_ns_per_elem(int32_t (*fn)(const int32_t *, size_t), const int32_t *arr,
                                size_t len)
{
    double best = 1e18;
    int repeat = 0;

    for (repeat = 0; repeat < REPEATS; repeat++) {
        uint64_t start = now_ns();
        uint64_t elapsed = 0;
        double per_elem = 0.0;

        sink = fn(arr, len);
        elapsed = now_ns() - start;
        per_elem = (double)elapsed / (double)len;

        if (per_elem < best) {
            best = per_elem;
        }
    }

    return best;
}

static void run_pair(const char *tag, const int32_t *arr, const char *kernel)
{
    if (strcmp(kernel, "cmov") != 0) {
        printf("%s branchy: %.2f ns/elem\n", tag, bench_ns_per_elem(asm_max_branchy, arr, N_ELEMS));
    }

    if (strcmp(kernel, "branchy") != 0) {
        printf("%s cmov:    %.2f ns/elem\n", tag, bench_ns_per_elem(asm_max_cmov, arr, N_ELEMS));
    }
}

int main(int argc, char **argv)
{
    const char *mode = argc > 1 ? argv[1] : "all";
    const char *kernel = argc > 2 ? argv[2] : "both";
    int32_t *adv_arr = NULL;
    int32_t *sorted_arr = NULL;
    uint32_t state = 0x12345678u;
    int32_t peak = 0;
    size_t i = 0;

    adv_arr = malloc((size_t)N_ELEMS * sizeof(*adv_arr));
    sorted_arr = malloc((size_t)N_ELEMS * sizeof(*sorted_arr));
    if (adv_arr == NULL || sorted_arr == NULL) {
        fprintf(stderr, "bench: out of memory\n");
        free(adv_arr);
        free(sorted_arr);

        return 1;
    }

    for (i = 0; i < N_ELEMS; i++) {
        int32_t value = 0;

        if ((next_rand(&state) & 1u) != 0u) {
            peak += 1 + (int32_t)(next_rand(&state) % 1000u);
            value = peak;
        } else {
            value = peak - 1 - (int32_t)(next_rand(&state) % 1000u);
        }

        adv_arr[i] = value;
        sorted_arr[i] = value;
    }

    qsort(sorted_arr, N_ELEMS, sizeof(*sorted_arr), compare_i32);

    if (asm_max_branchy(adv_arr, N_ELEMS) != asm_max_cmov(adv_arr, N_ELEMS)) {
        printf("max: mismatch\n");
        free(adv_arr);
        free(sorted_arr);

        return 1;
    }

    if (asm_max_branchy(sorted_arr, N_ELEMS) != asm_max_cmov(sorted_arr, N_ELEMS)) {
        printf("max: mismatch\n");
        free(adv_arr);
        free(sorted_arr);

        return 1;
    }

    printf("n = %u\n", (unsigned)N_ELEMS);
    if (strcmp(mode, "sorted") != 0) {
        run_pair("adversarial", adv_arr, kernel);
    }

    if (strcmp(mode, "adversarial") != 0) {
        run_pair("sorted", sorted_arr, kernel);
    }

    printf("max: ok\n");

    free(adv_arr);
    free(sorted_arr);
    adv_arr = NULL;
    sorted_arr = NULL;

    return 0;
}
