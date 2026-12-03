/*
 * The three LWJGL LZ4 entry points Stardew Valley calls, on the system's
 * liblz4. The game ships LWJGL's own liblwjgl_lz4.so, for x86_64 only,
 * and declares the calls (LWJGL.LZ4 in the game) with pointer-sized
 * arguments where LWJGL's Java bindings take 64-bit ones. Taking
 * pointers here matches the game on 32-bit targets too.
 */
#include <lz4.h>

#define EXPORT __attribute__((visibility("default")))

EXPORT int Java_org_lwjgl_util_lz4_LZ4_LZ4_1compressBound(void *env, void *clazz,
		int inputSize)
{
	(void)env; (void)clazz;
	return LZ4_compressBound(inputSize);
}

EXPORT int Java_org_lwjgl_util_lz4_LZ4_nLZ4_1compress_1default(void *env, void *clazz,
		const char *src, char *dst, int srcSize, int dstCapacity)
{
	(void)env; (void)clazz;
	return LZ4_compress_default(src, dst, srcSize, dstCapacity);
}

EXPORT int Java_org_lwjgl_util_lz4_LZ4_nLZ4_1decompress_1safe(void *env, void *clazz,
		const char *src, char *dst, int compressedSize, int dstCapacity)
{
	(void)env; (void)clazz;
	return LZ4_decompress_safe(src, dst, compressedSize, dstCapacity);
}
