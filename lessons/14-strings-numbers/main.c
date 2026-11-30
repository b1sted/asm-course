/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* main.c — C99 testbed: asm_strlen and asm_itoa against libc and snprintf. */

#include <inttypes.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

size_t asm_strlen(const char *s);
size_t asm_itoa(int64_t value, char *buf);
int64_t asm_atoi(const char *s);

#define BUF_SIZE 32u
#define SAMPLE_COUNT 4u
#define VALUE_COUNT 7u
#define TEXT_COUNT 5u

static int test_strlen(void)
{
    static const char *const samples[SAMPLE_COUNT] = {"", "a", "hello", "hello, world"};
    size_t index = 0;

    for (index = 0; index < SAMPLE_COUNT; index++) {
        size_t got = asm_strlen(samples[index]);
        size_t want = strlen(samples[index]);

        if (got != want) {
            printf("strlen mismatch for \"%s\": got %zu, want %zu\n", samples[index], got, want);

            return 1;
        }
    }

    printf("strlen: %u samples OK, \"hello\" = %zu\n", SAMPLE_COUNT, asm_strlen("hello"));

    return 0;
}

static int test_itoa(void)
{
    static const int64_t values[VALUE_COUNT] = {0, 7, -7, 42, -1234567890, INT64_MIN, INT64_MAX};
    char got[BUF_SIZE] = {0};
    char want[BUF_SIZE] = {0};
    size_t index = 0;

    for (index = 0; index < VALUE_COUNT; index++) {
        size_t length = asm_itoa(values[index], got);
        int written = snprintf(want, sizeof(want), "%" PRId64, values[index]);

        if (written < 0 || (size_t)written >= sizeof(want)) {
            printf("snprintf failed for %" PRId64 "\n", values[index]);

            return 1;
        }

        if (length != (size_t)written || strcmp(got, want) != 0) {
            printf("itoa mismatch for %" PRId64 ": got \"%s\", want \"%s\"\n", values[index], got,
                   want);

            return 1;
        }
    }

    printf("itoa: %u values OK, INT64_MIN = ", VALUE_COUNT);

    asm_itoa(INT64_MIN, got);
    printf("%s\n", got);

    return 0;
}

static int test_atoi(void)
{
    static const char *const texts[TEXT_COUNT] = {"0", "42", "-7", "9223372036854775807",
                                                  "-1234567890"};
    static const int64_t values[TEXT_COUNT] = {0, 42, -7, INT64_MAX, -1234567890};
    size_t index = 0;

    for (index = 0; index < TEXT_COUNT; index++) {
        int64_t got = asm_atoi(texts[index]);

        if (got != values[index]) {
            printf("atoi mismatch for \"%s\": got %" PRId64 ", want %" PRId64 "\n", texts[index],
                   got, values[index]);

            return 1;
        }
    }

    printf("atoi: %u strings OK, \"-1234567890\" = %" PRId64 "\n", TEXT_COUNT,
           asm_atoi("-1234567890"));

    return 0;
}

int main(void)
{
    if (test_strlen() != 0) {
        return 1;
    }

    if (test_itoa() != 0) {
        return 1;
    }

    if (test_atoi() != 0) {
        return 1;
    }

    return 0;
}
