#ifndef BOOTDBG_H
#define BOOTDBG_H
/* Build with EXTRA_DEFS=-DBOOT_DEBUG to print each boot stage on screen */
#ifdef BOOT_DEBUG
#include <debug.h>
#define BDBG(...) scr_printf(__VA_ARGS__)
#else
#define BDBG(...) ((void)0)
#endif
#endif
