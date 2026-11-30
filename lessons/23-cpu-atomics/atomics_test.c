/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* atomics_test.c — a race without a lock, spinlock, futex, TLS and false sharing. */

#include <inttypes.h>
#include <pthread.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <time.h>

#define THREADS 4
#define PLAIN_ROUNDS 100000
#define LOCK_ROUNDS 100000
#define FUTEX_ROUNDS 1000
#define TLS_ROUNDS 1000
#define FS_ROUNDS 2000000

void asm_spin_lock(uint32_t *lock);
int asm_spin_trylock(uint32_t *lock);
void asm_spin_unlock(uint32_t *lock);
void asm_futex_lock(uint32_t *lock);
void asm_futex_unlock(uint32_t *lock);
void asm_tls_bump(void);
uint64_t asm_tls_get(void);

typedef struct {
    volatile uint64_t *counter;
    uint32_t *lock;
    volatile uint64_t *field;
    uint64_t rounds;
    uint64_t seen;
} worker_arg_t;

static void race_inc(volatile uint64_t *counter)
{
    uint64_t value = *counter;

    *counter = value + 1;
}

static bool run_all(void *(*fn)(void *), worker_arg_t *args, size_t count)
{
    pthread_t tids[THREADS];
    size_t started = 0;
    size_t i = 0;

    for (i = 0; i < count; i++) {
        if (pthread_create(&tids[i], NULL, fn, &args[i]) != 0) {
            printf("pthread_create failed\n");
            break;
        }

        started++;
    }

    for (i = 0; i < started; i++) {
        if (pthread_join(tids[i], NULL) != 0) {
            printf("pthread_join failed\n");

            return false;
        }
    }

    return started == count;
}

static void *plain_worker(void *arg)
{
    worker_arg_t *w = arg;
    uint64_t i = 0;

    for (i = 0; i < w->rounds; i++) {
        race_inc(w->counter);
    }

    return NULL;
}

static void *spin_worker(void *arg)
{
    worker_arg_t *w = arg;
    uint64_t i = 0;

    for (i = 0; i < w->rounds; i++) {
        asm_spin_lock(w->lock);
        *w->counter = *w->counter + 1;
        asm_spin_unlock(w->lock);
    }

    return NULL;
}

static void *futex_worker(void *arg)
{
    worker_arg_t *w = arg;
    uint64_t i = 0;

    for (i = 0; i < w->rounds; i++) {
        asm_futex_lock(w->lock);
        *w->counter = *w->counter + 1;
        asm_futex_unlock(w->lock);
    }

    return NULL;
}

static void *tls_worker(void *arg)
{
    worker_arg_t *w = arg;
    uint64_t i = 0;

    for (i = 0; i < w->rounds; i++) {
        asm_tls_bump();
    }

    w->seen = asm_tls_get();

    return NULL;
}

static void *field_worker(void *arg)
{
    worker_arg_t *w = arg;
    uint64_t i = 0;

    for (i = 0; i < w->rounds; i++) {
        *w->field = *w->field + 1;
    }

    return NULL;
}

static uint64_t now_ns(void)
{
    struct timespec ts = {0, 0};

    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        return 0;
    }

    return (uint64_t)ts.tv_sec * UINT64_C(1000000000) + (uint64_t)ts.tv_nsec;
}

static bool run_false_sharing(volatile uint64_t *left, volatile uint64_t *right, uint64_t *elapsed)
{
    worker_arg_t args[THREADS] = {{0}};
    uint64_t start = 0;
    size_t i = 0;

    for (i = 0; i < THREADS; i++) {
        args[i].rounds = FS_ROUNDS;
        args[i].field = (i == 0u) ? left : right;
    }

    start = now_ns();
    if (!run_all(field_worker, args, 2)) {
        return false;
    }

    *elapsed = now_ns() - start;

    return true;
}

int main(void)
{
    volatile uint64_t plain_counter = 0;
    volatile uint64_t locked_counter = 0;
    volatile uint64_t futex_counter = 0;
    uint32_t spin_lock = 0;
    uint32_t futex_lock = 0;
    worker_arg_t args[THREADS] = {{0}};
    uint64_t total = (uint64_t)THREADS * PLAIN_ROUNDS;
    uint64_t locked_total = (uint64_t)THREADS * LOCK_ROUNDS;
    uint64_t futex_total = (uint64_t)THREADS * FUTEX_ROUNDS;
    uint64_t packed_ns = 0;
    uint64_t padded_ns = 0;
    size_t i = 0;
    int busy = -1;
    int free_after = -1;
    bool tls_ok = true;

    struct {
        volatile uint64_t left;
        volatile uint64_t right;
    } packed = {0, 0};
    struct {
        volatile uint64_t left;
        uint8_t pad[56];
        volatile uint64_t right;
    } padded = {0, {0}, 0};

    for (i = 0; i < THREADS; i++) {
        args[i].counter = &plain_counter;
        args[i].rounds = PLAIN_ROUNDS;
    }

    if (!run_all(plain_worker, args, THREADS)) {
        return 1;
    }

    printf("race: plain %" PRIu64 " -> %" PRIu64 "\n", total, plain_counter);
    if (plain_counter > total) {
        printf("race: counter above the limit\n");

        return 1;
    }

    for (i = 0; i < THREADS; i++) {
        args[i].counter = &locked_counter;
        args[i].lock = &spin_lock;
        args[i].rounds = LOCK_ROUNDS;
    }

    if (!run_all(spin_worker, args, THREADS)) {
        return 1;
    }

    printf("race: locked %" PRIu64 "\n", locked_counter);
    if (locked_counter != locked_total) {
        printf("race: spin lock lost an update\n");

        return 1;
    }

    asm_spin_lock(&spin_lock);
    busy = asm_spin_trylock(&spin_lock);
    asm_spin_unlock(&spin_lock);

    free_after = asm_spin_trylock(&spin_lock);
    asm_spin_unlock(&spin_lock);

    printf("trylock: busy=%d free=%d\n", busy, free_after);
    if (busy != 0 || free_after != 1) {
        printf("trylock: wrong result\n");

        return 1;
    }

    for (i = 0; i < THREADS; i++) {
        args[i].counter = &futex_counter;
        args[i].lock = &futex_lock;
        args[i].rounds = FUTEX_ROUNDS;
    }

    if (!run_all(futex_worker, args, THREADS)) {
        return 1;
    }

    printf("futex: %" PRIu64 "\n", futex_counter);
    if (futex_counter != futex_total) {
        printf("futex: lock lost an update\n");

        return 1;
    }

    for (i = 0; i < THREADS; i++) {
        args[i].rounds = TLS_ROUNDS;
    }

    if (!run_all(tls_worker, args, THREADS)) {
        return 1;
    }

    for (i = 0; i < THREADS; i++) {
        if (args[i].seen != TLS_ROUNDS) {
            tls_ok = false;
        }
    }

    if (asm_tls_get() != 0) {
        tls_ok = false;
    }

    printf("tls: per-thread %" PRIu64 ", main %" PRIu64 "\n", (uint64_t)TLS_ROUNDS, asm_tls_get());
    if (!tls_ok) {
        printf("tls: counters are not per-thread\n");

        return 1;
    }

    if (!run_false_sharing(&packed.left, &packed.right, &packed_ns)) {
        return 1;
    }

    if (!run_false_sharing(&padded.left, &padded.right, &padded_ns)) {
        return 1;
    }

    printf("false sharing: packed=%" PRIu64 " ns padded=%" PRIu64 " ns\n", packed_ns, padded_ns);

    printf("atomics: ok\n");

    return 0;
}
