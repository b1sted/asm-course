/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

/* probe.c — a C99 check of the first byte of the string returned by asm_marker(). */

#include <stdint.h>

extern const char *asm_marker(void);

int main(void)
{
    const char *marker = asm_marker();

    if (marker[0] != 'a') {
        return 1;
    }

    return 0;
}
