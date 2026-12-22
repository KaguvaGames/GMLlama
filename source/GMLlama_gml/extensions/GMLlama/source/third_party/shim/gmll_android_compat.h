// GMLlama: llama.cpp's llama-mmap.cpp calls posix_madvise, which Android has only from API 23. GameMaker builds for API 21:
// there it is madvise, which takes the same advice (forced into llama.cpp's files on Android by CMakeLists.txt).
#pragma once
#if defined(__ANDROID__) && __ANDROID_API__ < 23
#include <stddef.h>
#include <sys/mman.h>
#define POSIX_MADV_NORMAL MADV_NORMAL
#define POSIX_MADV_RANDOM MADV_RANDOM
#define POSIX_MADV_SEQUENTIAL MADV_SEQUENTIAL
#define POSIX_MADV_WILLNEED MADV_WILLNEED
#define POSIX_MADV_DONTNEED MADV_DONTNEED
static inline int posix_madvise(void* addr, size_t len, int advice) { return madvise(addr, len, advice); }
#endif
