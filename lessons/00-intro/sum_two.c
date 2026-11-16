/* SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0 */

#include <stdint.h>

int32_t sum_two(int32_t a, int32_t b)
{
    return a + b;
}

int main(void)
{
    return sum_two(20, 22) == 42 ? 0 : 1;
}
