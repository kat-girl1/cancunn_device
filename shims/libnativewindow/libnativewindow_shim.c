#define _GNU_SOURCE

#include <dlfcn.h>

#include <android/hardware_buffer.h>
#include <cutils/native_handle.h>


static void* get_real(const char* name)
{
    static void* handle;

    if (!handle)
        handle = dlopen("libnativewindow.so", RTLD_NOW);

    return dlsym(handle, name);
}


int AHardwareBuffer_allocate(
        const AHardwareBuffer_Desc* desc,
        AHardwareBuffer** outBuffer)
{
    typedef int (*fn)(
        const AHardwareBuffer_Desc*,
        AHardwareBuffer**);

    return ((fn)get_real("AHardwareBuffer_allocate"))
        (desc, outBuffer);
}


void AHardwareBuffer_acquire(
        AHardwareBuffer* buffer)
{
    typedef void (*fn)(AHardwareBuffer*);

    ((fn)get_real("AHardwareBuffer_acquire"))
        (buffer);
}


void AHardwareBuffer_release(
        AHardwareBuffer* buffer)
{
    typedef void (*fn)(AHardwareBuffer*);

    ((fn)get_real("AHardwareBuffer_release"))
        (buffer);
}


void AHardwareBuffer_describe(
        const AHardwareBuffer* buffer,
        AHardwareBuffer_Desc* outDesc)
{
    typedef void (*fn)(
        const AHardwareBuffer*,
        AHardwareBuffer_Desc*);

    ((fn)get_real("AHardwareBuffer_describe"))
        (buffer, outDesc);
}


int AHardwareBuffer_createFromHandle(
        const AHardwareBuffer_Desc* desc,
        const native_handle_t* handle,
        int method,
        AHardwareBuffer** outBuffer)
{
    typedef int (*fn)(
        const AHardwareBuffer_Desc*,
        const native_handle_t*,
        int,
        AHardwareBuffer**);

    return ((fn)get_real("AHardwareBuffer_createFromHandle"))
        (desc, handle, method, outBuffer);
}


const native_handle_t* AHardwareBuffer_getNativeHandle(
        const AHardwareBuffer* buffer)
{
    typedef const native_handle_t* (*fn)(
        const AHardwareBuffer*);

    return ((fn)get_real("AHardwareBuffer_getNativeHandle"))
        (buffer);
}
