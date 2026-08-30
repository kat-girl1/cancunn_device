#include <stddef.h>
#include <string.h>
#include <link.h>

/*
 * --------------------------------------------------------
 * Kat Nekosby was here!
 * Shim Motorola / Mediatek ARM32 Compatability
 * 08/29/26 - So It Begins...
 * --------------------------------------------------------
 */

/*
 * ARM32 compatibility shim for legacy Motorola/MediaTek vendor binaries.
 *
 * The affected vendor binaries reference:
 *
 *     __aeabi_mem*
 *     __gnu_Unwind_Find_exidx
 *
 * using the historical LIBC_PRIVATE symbol version.
 *
 * The actual operations are delegated to the normal AOSP libc/libdl
 * interfaces.
 */

/*
 * -------------------------------------------------------------------------
 * AEABI memory functions
 * -------------------------------------------------------------------------
 *
 * AEABI memset argument order is:
 *
 *     (dest, size, value)
 *
 * whereas libc memset() is:
 *
 *     (dest, value, size)
 */

void __aeabi_idiv0(int x)
{
    (void)x;
}

void __aeabi_uidiv0(unsigned int x)
{
    (void)x;
}

void __aeabi_memcpy(void *dest, const void *src, size_t n)
{
    memcpy(dest, src, n);
}

void __aeabi_memcpy4(void *dest, const void *src, size_t n)
{
    memcpy(dest, src, n);
}

void __aeabi_memcpy8(void *dest, const void *src, size_t n)
{
    memcpy(dest, src, n);
}

void __aeabi_memmove(void *dest, const void *src, size_t n)
{
    memmove(dest, src, n);
}

void __aeabi_memmove4(void *dest, const void *src, size_t n)
{
    memmove(dest, src, n);
}

void __aeabi_memmove8(void *dest, const void *src, size_t n)
{
    memmove(dest, src, n);
}

void __aeabi_memset(void *dest, size_t n, int c)
{
    memset(dest, c, n);
}

void __aeabi_memset4(void *dest, size_t n, int c)
{
    memset(dest, c, n);
}

void __aeabi_memset8(void *dest, size_t n, int c)
{
    memset(dest, c, n);
}

void __aeabi_memclr(void *dest, size_t n)
{
    memset(dest, 0, n);
}

void __aeabi_memclr4(void *dest, size_t n)
{
    memset(dest, 0, n);
}

void __aeabi_memclr8(void *dest, size_t n)
{
    memset(dest, 0, n);
}

void __aeabi_memcpy16(void *dest, const void *src, size_t n)
{
    memcpy(dest, src, n);
}

void __aeabi_memmove16(void *dest, const void *src, size_t n)
{
    memmove(dest, src, n);
}

void __aeabi_memset16(void *dest, size_t n, int c)
{
    memset(dest, c, n);
}

void __aeabi_memclr16(void *dest, size_t n)
{
    memset(dest, 0, n);
}

/*
 * --------------------------------------------------
 * Add integer division helpers
 * 15:03 08/29/26: integer division helpers, GO!
 * 15:08 08/29/26: __aeabi_ldivmod
 * --------------------------------------------------
 */

long long __aeabi_ldivmod(long long a, long long b)
{
    return a / b;
}

float __aeabi_l2f(long long x)
{
    return (float)x;
}

long long __aeabi_f2lz(float x)
{
    return (long long)x;
}

int __aeabi_idiv(int a, int b)
{
    return a / b;
}

int __aeabi_idivmod(int a, int b)
{
    return a % b;
}

unsigned int __aeabi_uidiv(unsigned int a, unsigned int b)
{
    return a / b;
}

unsigned int __aeabi_uidivmod(unsigned int a, unsigned int b)
{
    return a % b;
}

unsigned long long __aeabi_uldivmod(unsigned long long a,
                                    unsigned long long b)
{
    return a / b;
}

/*
 * ------------------------------------------------------
 * Floating point ARM EABI fix
 * 15:14 08/29/26 Added Section
 * ------------------------------------------------------
 */
 
float __aeabi_d2f(double x)
{
    return (float)x;
}

int __aeabi_d2iz(double x)
{
    return (int)x;
}

long long __aeabi_d2lz(double x)
{
    return (long long)x;
}

unsigned long long __aeabi_d2ulz(double x)
{
    return (unsigned long long)x;
}

unsigned int __aeabi_d2uiz(double x)
{
    return (unsigned int)x;
}

double __aeabi_f2d(float x)
{
    return (double)x;
}

int __aeabi_f2iz(float x)
{
    return (int)x;
}

double __aeabi_i2d(int x)
{
    return (double)x;
}

double __aeabi_l2d(long long x)
{
    return (double)x;
}

double __aeabi_ui2d(unsigned int x)
{
    return (double)x;
}

double __aeabi_dadd(double a, double b)
{
    return a + b;
}

double __aeabi_dsub(double a, double b)
{
    return a - b;
}

double __aeabi_drsub(double a, double b)
{
    return b - a;
}

double __aeabi_dmul(double a, double b)
{
    return a * b;
}

double __aeabi_ddiv(double a, double b)
{
    return a / b;
}

float __aeabi_fadd(float a, float b)
{
    return a + b;
}

float __aeabi_fmul(float a, float b)
{
    return a * b;
}


/*
 * ------------------------------------------------------
 * Compare Helpers ARM EABI fix
 * 15:14 08/29/26 Added Section
 * ------------------------------------------------------
 */

int __aeabi_cdcmpeq(double a, double b)
{
    return a == b ? 0 : (a < b ? -1 : 1);
}

int __aeabi_cdcmple(double a, double b)
{
    return a <= b ? 0 : 1;
}

int __aeabi_cdrcmple(double a, double b)
{
    return b <= a ? 0 : 1;
}


/*
 * -------------------------------------------------------------------------
 * ARM exception index lookup
 * -------------------------------------------------------------------------
 * __gnu_Unwind_Find_exidx is an ARM32 EABI interface.
 * It is not needed by the ARM64 Vulkan blob.
 */

#if defined(__arm__)

#include <unwind.h>

extern _Unwind_Ptr dl_unwind_find_exidx(_Unwind_Ptr pc, int *pcount);

_Unwind_Ptr __gnu_Unwind_Find_exidx(_Unwind_Ptr pc, int *pcount)
{
    return dl_unwind_find_exidx(pc, pcount);
}

#endif
