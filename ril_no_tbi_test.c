#include <malloc.h>
#include <stdio.h>

#define M_BIONIC_SET_HEAP_TAGGING_LEVEL (-204)
#define M_HEAP_TAGGING_LEVEL_NONE 0

__attribute__((constructor))
static void disable_heap_tagging(void) {
    int r = mallopt(M_BIONIC_SET_HEAP_TAGGING_LEVEL,
                    M_HEAP_TAGGING_LEVEL_NONE);
    fprintf(stderr, "RIL TBI TEST: mallopt(NONE) = %d\n", r);
}
