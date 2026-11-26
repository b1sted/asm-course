/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>

static int32_t tooling_marker(int32_t value)
{
    return value * 3 + 1;
}

int main(void)
{
    printf("%" PRId32 "\n", tooling_marker(14));

    return 0;
}
