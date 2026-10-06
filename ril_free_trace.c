#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>

typedef void (*free_fn)(void *);

static free_fn real_free;

void free(void *ptr) {
    if (!real_free)
        real_free = (free_fn)dlsym(RTLD_NEXT, "free");

    fprintf(stderr, "RIL FREE TRACE: free(%p)\n", ptr);
    real_free(ptr);
}
