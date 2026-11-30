/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

#include <stdint.h>
#include <string.h>

void asm_with_cfi(void);
void asm_without_cfi(void);

void asm_fault(void)
{
    volatile uint8_t *null_page = NULL;

    /* A deliberate crash: the lesson examines stack unwinding after SIGSEGV. */
    /* cppcheck-suppress nullPointer */
    *null_page = 1;
}

int main(int argc, char **argv)
{
    if (argc > 1 && strcmp(argv[1], "with") == 0) {
        asm_with_cfi();
    } else {
        asm_without_cfi();
    }

    return 0;
}
