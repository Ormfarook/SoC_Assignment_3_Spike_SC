#include <stdint.h>
typedef long ssize_t;
volatile uint64_t tohost   __attribute__((section(".tohost"), aligned(64)));
volatile uint64_t fromhost __attribute__((section(".tohost"), aligned(64)));

void TrafficGen_copy_rw(double *a_array, double *b_array, ssize_t *array_size, int *pause, int rd_percentage);

#ifndef RATIO
#define RATIO 50
#endif
#ifndef PAUSE
#define PAUSE 0
#endif
#ifndef PASSES
#define PASSES 2
#endif
#define ELEMS (512 * 1024)              /* 4 MB per array, larger than the 512 KB L2 */

/* padding: the kernel's last iteration reads/writes slightly past the end */
static double a_arr[ELEMS + 1024] __attribute__((aligned(64)));
static double b_arr[ELEMS + 1024] __attribute__((aligned(64)));

int main(void) {
    ssize_t n = ELEMS;
    int pause = PAUSE;
    for (int p = 0; p < PASSES; p++)
        TrafficGen_copy_rw(a_arr, b_arr, &n, &pause, RATIO);
    return 0;
}
