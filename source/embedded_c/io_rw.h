#ifndef _IO_RW_H_INCLUDED
#define _IO_RW_H_INCLUDED

/* Old
#define sw_base     0xc0000180
#define data_reg    0
sw = *(volatile uint32_t *) (0xc0000180);

#define sw_base     0xc0000180
#define data_reg    0
sw = *(volatile uint32_t *) (sw_base + 4*data_reg);
*/

// Library
#include <inttypes.h> 
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef _VENDOR_IO_ACCESS_USED

/*
 * read an io register.
 * @param base_addr base address of an io core
 * @param offset register word offset.
 * @return 32-bit data of the register
 * @note macro calculates the byte address of the register and then read
 */
#define io_read(base_addr, offset) \
        (*(volatile uint32_t *)((uint32_t)(base_addr) + ((uint32_t)(offset) << 2)))

// if base_addr = sw_base, offset = data_reg => sw = io_read(0xc0000180)

/*
 * write an io register
 * @param base_addr base address of an io core
 * @param offset register word offset
 * @param data 32-bit data
 */
#define io_write(base_addr, offset, data) \
        (*(volatile uint32_t *)((uint32_t)(base_addr) + ((uint32_t)(offset) << 2)) = (uint32_t)(data))

#endif  // _VENDOR_IO_ACCESS_USED

/*
 * calculate base address of a memory mapped io core slot.
 * @param base base-address of FPro system.
 * @param core designated io core slot number.
 * @return base address of the core
 * @note that there are 32 words per core.
 */
#define get_core_addr(base, core_id) \
    ((uint32_t)(base) + (((uint32_t)(core_id)) << 7))


// ================= High-level =================
#define core_read(base, core, reg) \
    io_read(get_core_addr((base), (core)), (reg))
/*
core_read(0xC0000000, 3, 0);
get_core_addr(0xC0000000, 3)
= 0xC0000000 + (3 << 7)
= 0xC0000180
io_read(0xC0000180, 0)
= *(volatile uint32_t *)(0xC0000180 + (0 << 2))
*(volatile uint32_t *)0xC0000180
*/

#define core_write(base, core, reg, data) \
    io_write(get_core_addr((base), (core)), (reg), (data))

#ifdef __cplusplus
} // extern "C"
#endif

#endif /* _IO_RW_H_INCLUDED */