/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* arena_test.c — pages, lazy memory allocation and 1000 blocks from the arena. */

#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define ARENA_PAGES 256
#define PAGE_SIZE 4096
#define BLOCK_BYTES 64
#define BLOCK_COUNT 1000
#define BLOCK_ALIGN 16

typedef struct {
    uint8_t *base;
    size_t size;
    size_t used;
} arena_t;

int asm_arena_init(arena_t *arena, size_t pages);
void *asm_arena_alloc(arena_t *arena, size_t bytes);
void asm_arena_destroy(arena_t *arena);

static size_t vm_rss_kb(void)
{
    FILE *fp = NULL;
    char line[256];
    size_t kb = 0;

    fp = fopen("/proc/self/status", "r");
    if (fp == NULL) {
        return 0;
    }

    while (fgets(line, sizeof(line), fp) != NULL) {
        if (strncmp(line, "VmRSS:", 6) == 0) {
            if (sscanf(line, "VmRSS: %zu kB", &kb) != 1) {
                kb = 0;
            }

            break;
        }
    }

    fclose(fp);

    return kb;
}

static bool print_mapping(const uint8_t *addr)
{
    FILE *fp = NULL;
    char line[512];
    unsigned long start = 0;
    unsigned long end = 0;
    bool found = false;

    fp = fopen("/proc/self/maps", "r");
    if (fp == NULL) {
        return false;
    }

    while (fgets(line, sizeof(line), fp) != NULL) {
        if (sscanf(line, "%lx-%lx", &start, &end) != 2) {
            continue;
        }

        if ((uintptr_t)addr >= (uintptr_t)start && (uintptr_t)addr < (uintptr_t)end) {
            printf("mapping: %lx-%lx %s", start, end, strchr(line, ' ') + 1);
            found = true;
            break;
        }
    }

    fclose(fp);

    return found;
}

int main(void)
{
    arena_t arena = {NULL, 0, 0};
    void *blocks[BLOCK_COUNT];
    size_t before = 0;
    size_t after = 0;
    size_t i = 0;
    uint8_t *page = NULL;
    int rc = 1;

    if (asm_arena_init(&arena, ARENA_PAGES) != 0) {
        printf("arena: init failed\n");

        return 1;
    }

    printf("arena: base=%p size=%zu\n", (void *)arena.base, arena.size);

    before = vm_rss_kb();
    page = arena.base;
    for (i = 0; i < ARENA_PAGES; i++) {
        page[i * PAGE_SIZE] = (uint8_t)i;
    }

    after = vm_rss_kb();
    printf("rss: before=%zu kB after=%zu kB\n", before, after);
    if (after < before + ARENA_PAGES * (PAGE_SIZE / 1024) / 2) {
        printf("rss: touched pages are not resident\n");
        goto cleanup;
    }

    for (i = 0; i < BLOCK_COUNT; i++) {
        blocks[i] = asm_arena_alloc(&arena, BLOCK_BYTES);
        if (blocks[i] == NULL) {
            printf("alloc: failed at %zu\n", i);
            goto cleanup;
        }

        if (((uintptr_t)blocks[i] % BLOCK_ALIGN) != 0u) {
            printf("alloc: misaligned at %zu\n", i);
            goto cleanup;
        }

        if (i > 0 && (uint8_t *)blocks[i] != (uint8_t *)blocks[i - 1] + BLOCK_BYTES) {
            printf("alloc: gap at %zu\n", i);
            goto cleanup;
        }

        memset(blocks[i], (int)(i & 0xFFu), BLOCK_BYTES);
    }

    for (i = 0; i < BLOCK_COUNT; i++) {
        if (((uint8_t *)blocks[i])[BLOCK_BYTES - 1] != (uint8_t)(i & 0xFFu)) {
            printf("alloc: overwritten at %zu\n", i);
            goto cleanup;
        }
    }

    printf("alloc: %d blocks ok, used=%zu\n", BLOCK_COUNT, arena.used);

    if (!print_mapping(arena.base)) {
        printf("mapping: not found\n");
        goto cleanup;
    }

    asm_arena_destroy(&arena);
    if (arena.base != NULL || arena.size != 0u || arena.used != 0u) {
        printf("arena: destroy left fields\n");
        goto cleanup;
    }

    printf("arena: ok\n");
    rc = 0;

cleanup:
    return rc;
}
