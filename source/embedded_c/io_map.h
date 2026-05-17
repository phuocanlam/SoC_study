/*********************************************************************
 * @file io_map.h
 * *
 * @brief define io map and system frequency
 *
 * file contains constants to specify io and video configuration:
 *   - base address the subsystem
 *   - core # with a symbolic constant
 *   - definitions must match the io_map.svh of the hardware platform
 *   - file should be updated when io subsystem changes
 *   - if desired, include multiple configuration and
 *     use #ifdef to select desired one
 *
 *
 * @version v1.0: initial release
 *********************************************************************/

#ifndef _IO_MAP_INCLUDED
#define _IO_MAP_INCLUDED

#ifdef __cplusplus
extern "C" {
#endif

/**********************************************************************
 * Xilinx nexys4 ddr board "sampler/daisy" configuration
 *********************************************************************/
// #ifdef _NEXYS4

// system clock rate in MHz; used for timer and uart
#define SYS_CLK_FREQ        100

//io base address for microBlaze MCS
#define BRIDGE_BASE_ADDR    0xc0000000

// slot module definition
// format: CORE#_ModuleType_Name
#define CORE0_SYS_TIMER     0
#define CORE1_UART1         1
#define CORE2_LED           2
#define CORE3_SW            3
#define CORE4_USER          4
#define CORE5_XDAC          5
#define CORE6_PWM           6
#define CORE7_BTN           7
#define CORE8_SSEG          8
#define CORE9_SPI           9
#define CORE10_I2C          10
#define CORE11_PS2          11
#define CORE12_DDFS         12
#define CORE13_ADSR         13

// video module definition
#define V0_SYNC             0
#define V1_MOUSE            1
#define V2_OSD              2
#define V3_GHOST            3
#define V4_USER4            4
#define V5_USER5            5
#define V6_GRAY             6
#define V7_BAR              7

// video frame buffer
#define FRAME_OFFSET        0x00c00000
#define FRAME_BASE          BRIDGE_BASE_ADDR + FRAME_OFFSET

// #endif    // _NEXYS4
/*********************************************************************/

#ifdef __cplusplus
} // extern "C"
#endif


#endif  /*_IO_MAP_INCLUDED*/