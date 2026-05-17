# SoC Design

## 1. SoC Architecture

This section describes the overall architecture of the SoC, including the main processing blocks, interconnect, and peripheral integration.

## 2. Memory Map

The SoC uses memory-mapped I/O to access peripheral registers.

<img src="./images/memory_mapped_io.png" width="600" height="400" />

To access I/O register `1` in `timer_core`, the address is `0x0101`.

<img src="./images/memory_alignment.png" width="600" height="400" />

- 32-bit `byte` addressable
- 30-bit `word` addressable 

## 3. I/O Register Map

This section defines the register layout, address offsets, and function of each I/O register.  

<img src="./images/io_reg_map.png" width="600" height="400" />

## 4. I/O Address Space

<img src="./images/io_addr_space.png" width="600" height="400" />

## 5. MMIO Adrress Space

<img src="./images/mmio_addr_space.png" width="700" height="400" />  

 - Provides 64 slots = 2^6
 - Each I/O core has 32 register = 2^5
 - Each register is 32 bits wide (i.e. word)
 - Total requirement 2^6 * 2^5 = 2^11 words = 2^13 bytes
 - `0000_0000_000s_ssss_srrr_rrxx`

## 6. Review of C Pointers

<img src="./images/pointer.png" width="600" height="400" />

`&` take the address
`*` take the value

- `ptr0 = &x;`: Take the addres of `x = 2` is `ptr0 = 0x02`
- `y = *ptr0` : At the address `0x02`, the value will be assigned to `y = 2`

<img src="./images/pointer_1.png" width="600" height="400" />

- `*ptr0 = z` : At the address `0x02`, the value will be updated to `x = 10`

<img src="./images/pointer_2.png" width="600" height="400" />

- If `z = *ptr1`, it would be error because `ptr1` has not been declared.
- `*ptr1 = *ptr0;`: it would be error because `ptr1` has not been declared.
- `ptr1 = ptr0;`: `ptr1` and `ptr0` will point to location `0x02`

<img src="./images/pointer_3.png" width="600" height="400" />

- `*ptr1 = 5;`: `ptr1` will point to location `0x02` and update the value to `[0x02] = 5`

<img src="./images/pointer_4.png" width="600" height="400" />

- `ptr1 = malloc(sizeof(int));` allocate new location for pointer `ptr1`

<img src="./images/pointer_5.png" width="600" height="400" />


## 7. C Pointers for I/O Registers

In a bare metal system, an I/O register is assigned with a memory address, which can be thought as a value of a pointer. We know the explicit value of the address and must use this value to access the register

```c++
int sw;                 // input from the switches
int pattern = 0x0055;   // out to leds

sw = *(0xc0000100);
*(0xc0000180) = pattern;
```

![Pointer in C](./images/pointer_6.png)

However, the statements are primitive and difficult to comprehend. A more robust method is discussed in the next section.

## 8. Modules Base Addresses.

`base address of slot n = bridge_base_address + n*32*4`  

For example:  
Address of slot 3:  `base address of slot n = 0xc000_0000 + 3*32*4  = 0xc000_0180`  
Address of slot 31: `base address of slot n = 0xc000_0000 + 31*32*4 = 0xc000_0f80`  

## 9. I/O map headers
C/C++ Header file `chu_io_map.h` maintains address mapping information for C/C++ code.  
```c
#define S0_SYS_TIMER    0   // Slot 0
#define S1_UART         1   // Slot 1
#define S2_LED          2   // Slot 2
#define S0_SW           3   // Slot 3
``` 
Systemverilog Header file `chu_io_map.svh` maintains address mapping information for SystemVerilog code.  
```verilog
`define S0_SYS_TIMER    0
`define S1_UART         1
`define S2_LED          2
`define S0_SW           3
```

For example:  
<table>
<tr>
<th> chu_io_map.h (C++)</th>
<th> chu_io_map.svh (SystemVerilog)</th>
</tr>
<tr>
<td valign="top">

```c++
#ifndef _CHU_IO_MAP_INCLUDED
#define _CHU_IO_MAP_INCLUDED

#ifdef __cplusplus
extern "C" {
#endif

// #ifdef _NEXYS4

// system clock rate in MHz;
// used for timer and uart
#define SYS_CLK_FREQ 100

//io base address for microBlaze MCS
#define BRIDGE_BASE 0xc0000000

// slot module definition
// format: Slot#_ModuleType_Name
#define S0_SYS_TIMER  0
#define S1_UART1      1
#define S2_LED        2
#define S3_SW         3
#define S4_USER       4
#define S5_XDAC       5
#define S6_PWM        6
#define S7_BTN        7
#define S8_SSEG       8
#define S9_SPI        9
#define S10_I2C      10
#define S11_PS2      11
#define S12_DDFS     12
#define S13_ADSR     13

// video module definition
#define V0_SYNC      0
#define V1_MOUSE     1
#define V2_OSD       2
#define V3_GHOST     3
#define V4_USER4     4
#define V5_USER5     5
#define V6_GRAY      6
#define V7_BAR       7

// video frame buffer
#define FRAME_OFFSET 0x00c00000
#define FRAME_BASE  BRIDGE_BASE+FRAME_OFFSET

// #endif    // _NEXYS4

#ifdef __cplusplus
} // extern "C"
#endif

#endif  // _CHU_IO_MAP_INCLUDED
```
  
</td>
<td valign="top" >

```verilog
`ifndef _CHU_IO_MAP_INCLUDED
`define _CHU_IO_MAP_INCLUDED







// system clock rate in MHz;
// used for timer, uart, ddfs etc
`define SYS_CLK_FREQ 100

//io base address for microBlaze MCS
`define BRIDGE_BASE 0xc0000000

// slot module definition
// format: SLOT`_ModuleType_Name
`define S0_SYS_TIMER  0
`define S1_UART1      1
`define S2_LED        2
`define S3_SW         3
`define S4_USER       4
`define S5_XDAC       5
`define S6_PWM        6
`define S7_BTN        7
`define S8_SSEG       8
`define S9_SPI        9
`define S10_I2C      10
`define S11_PS2      11
`define S12_DDFS     12
`define S13_ADSR     13

// video module definition
`define V0_SYNC      0
`define V1_MOUSE     1
`define V2_OSD       2
`define V3_GHOST     3
`define V4_USER4     4
`define V5_USER5     5
`define V6_GRAY      6
`define V7_BAR       7

// video frame buffer
`define FRAME_OFFSET 0x00c00000
`define FRAME_BASE   BRIDGE_BASE+FRAME_OFFSET







`endif //_CHU_IO_MAP
```

</td>
</tr>
</table>

Using `#include inttypes.h` libaray
- `int8_t`   : signed 8-bit integer
- `uint8_t`  : unsigned 8-bit integer
- `int16_t`  : signed 16-bit integer
- `uint16_t` : unsigned 16-bit integer
- `int32_t`  : signed 32-bit integer
- `uint32_t` : unsigned 32-bit integer
- `int64_t`  : signed 64-bit integer
- `uint64_t` : unsigned 64-bit integer

Using `volatile` to tell the compiler that don't optimize or cache things in here.
```cpp
int sw; // input from switches
sw = *(volatile uint32_t *) (0xc0000180);
```
```cpp
#define sw_base  0xc0000180
#define data_reg 0
int sw; // input from switches
sw = *(volatile uint32_t *) (sw_base + 4 * data_reg);
```
Good tip by using `macro`
```cpp
#define sw_base  0xc0000180
#define data_reg 0
#define io_read(base_addr, offset)  (*(volatile uint32_t *) (sw_base + 4 * data_reg))
int sw; // input from switches
sw = io_read(sw_base, data_reg);
```

Good tip by using `struct`
```cpp
typedef struct {
    volatile uint32_t SYS_TIMER;
    volatile uint32_t UART1;
    volatile uint32_t LED;
    volatile uint32_t SW;
} io_map_t;

#define IO_MAP ((io_map_t *)0xc0000000)

// use
int sw = IO_MAP->SW;
```
Reading
```cpp
#define get_slot_addr(mmio_base, slot) ((uint32_t) (mmio_base + slot * 32 * 4))

#define io_read(base_addr, offset)  (*(volatile uint32_t *) (sw_base + 4 * data_reg))

#include "chu_io_map.h"

#define sw_base get_slot_addr(BRIDGE_BASE, S3_SW)
#define data_reg 0

int sw; // input from switches
sw = io_read(sw_base, data_reg);
```
Writing
```cpp
int pattern = 0x0055; // output to LEDs
*(0xc0000100) = pattern;
```
```cpp
#define get_slot_addr(mmio_base, slot) ((uint32_t) (mmio_base + slot * 32 * 4))

#define io_write(base_addr, offset, data)  (*(volatile uint32_t *) (sw_base + 4 * data_reg) = data)

#include "chu_io_map.h"

#define led_base get_slot_addr(BRIDGE_BASE, S2_LED)
#define data_reg 0

int pattern = 0x0055; // output to LEDs
sw = io_write(led_base, data_reg, pattern);
```
`chu_io_rw.h`
```cpp
/*****************************************************************//**
 * @file chu_io_rw.h
 *
 * @brief Define io rd/wr and address calculation macros
 * @author p chu
 * @version v1.0: initial release
 *********************************************************************/

#ifndef _CHU_IO_RW_H_INCLUDED
#define _CHU_IO_RW_H_INCLUDED

// library
#include <inttypes.h>    // to use unitN_t type
#ifdef __cplusplus
extern "C" {
#endif

/**********************************************************************
 * generic low-level read and write access
 *  - offset: 32-bit word offset relative to base
 *  - 4*offset used for byte address
 *  - must bypass data cache for I/O access
 *  - may be replaced with vendor provided macros
 *   (if _VENDOR_IO_ACCESS_USED is defined)
 *********************************************************************/
#ifndef _VENDOR_IO_ACCESS_USED

/**
 * read an io register.
 * @param base_addr base address of an io core
 * @param offset register word offset.
 * @return 32-bit data of the register
 * @note macro calculates the byte address of the register and then read
 */
#define io_read(base_addr, offset) \
   (*(volatile uint32_t *)((base_addr) + 4*(offset)))

/**
 * write an io register
 * @param base_addr base address of an io core
 * @param offset register word offset
 * @param data 32-bit data
 */
#define io_write(base_addr, offset, data) \
   (*(volatile uint32_t *)((base_addr) + 4*(offset)) = (data))

#endif  // _VENDOR_IO_ACCESS_USED
/**
 * calculate base address of a memory mapped io slot.
 * @param base base-address of FPro system.
 * @param slot designated io slot number.
 * @return base address of the slot
 * @note that there are 32 words per slot.
 */
#define get_slot_addr(base, slot) \
		((uint32_t)((base) + (slot)*32*4))

/**
 * Calculate base address of a video system slot.
 * @param base base-address of FPro system.
 * @param sprite designated video sprite slot number.
 * @return base address of the sprite
 * @note there are 2^14 words per slot.
 *      0x008000000 is the memory space for video system
 */
#define get_sprite_addr(base, sprite) \
		((uint32_t)((base) + 0x00800000 + (sprite)*16384*4))
#ifdef __cplusplus
} // extern "C"
#endif

#endif /* _CHU_IO_RW_H_INCLUDE
```

## 10. Low Level C operation

<img src="./images/c_operation.png" />

```cpp
uint8_t d = 0xd2;             // 1101_0010; data
uint8_t mask = 0x30;          // 0011_0000; mask; bits 4 and 5 asserted
uint8_t a0, a1, a2, a3, a4;   // 

a0 = ~0;                      // 1111_1111; max uint8_t number;
a1 = d & mask;                // 0001_0000; isolate bits 4 and 5;
a2 = d & ~mask;               // 1100_0010; clear bits 4 and bit 5;
a3 = d | mask;                // 1111_0010; set bits 4 and 5 to 1;
a4 = d ^ mask;                // 1110_0010; toggle bits 4 and 5;
```
Single Bit Manipulation in C
`chu_init.h`
```cpp
#define bit_set(data, n) (data |= (1UL << n))
#define bit_clear(data, n) (data &= ~(1UL << n))
#define bit_toggle(data, n) (data ^= (1UL << n))
#define bit_read(data, n) ((data>>n) & 0x01)
#define bit_write(data, n, bitvalue) (bitvalue ? bit_set(data,n) : bit_clear(data,n))
#define bit(n) (1UL << n)
```
For example: `(data &= ~(1UL << n))` when `bit_clear(0000_0001, 5)`  
data = `0000_0001`, shift left to 5 = `0010_0000`, `~0010_0000` = `1101_1111`

### 10.5.2. Unpacking and Packing

<img src="./images/unpacking.png" />

```cpp
// Unpacking
uint32_t iodata;
uint16_t num;
char ch1, ch0;

iodata = io_read(...); // provide slot base address and register offet
num = (uint16_t) ((iodata & 0xffff0000) >> 16);
ch1 = (char)     ((iodata & 0x0000ff00) >> 8);
ch0 = (char)     ((iodata & 0x000000ff));
```
```cpp
// Packing
uint32_t iodata;
uint16_t num;
char ch1, ch0;

iodata = (uint32_t) num;                  // num in bits [15:0]
iodata = (iodata << 8) | (uint32_t) ch1;  // num in bits [23:8],  cha1 in bits [7:0]
iodata = (iodata << 8) | (uint32_t) ch0;  // num in bits [31:16], cha1 in bits [15:8], cha0 in bits [7:0]
iowrite(..., iodata); // provide slot base address and register offset.
```

## 12. Device Drivers

A device driver is a layer of routines that operate and control a particular peripheral device. In a bare metal system, a driver acts as an interface between the hardware and an application program and enables the application program to access hardware functions without needing to know precise details

<img src="./images/driver.png" /> <br>

A class is defined for each IP core and contains the following components:

- Initialization routine. This code is associated with the constructor of the class and will be executed when an instance is created.
- Operations. The core operations are defined and invoked by the *member functions (methods)* of the class.
- Device state. The information is maintained in the private section of the class and can only be accessed by the methods defined in the class.

### 12.1 GPO and GPI Core Drivers
It is a good practice to split a C++ class into two files. The class definition goes into the header file (with an extension of .h) and the class implementation goes to the C++ code file (with an extension of .cpp).

In `gpio_core.h` file,
```cpp
class GpoCore {
   /* register map */
   enum {
      DATA_REG = 0 // data register
   };

   public: 
      GpoCore(uint32_t core_base_addr);      // Constructor
      ~GpoCore();                            // DeConstructor - not used
      /* methods */
      void write(uint32_t data);             // write a 32-bit word
      void write(int bit_value, int bit_pos) // write 1 bit 

   private:
      uint32_t base_addr;
      uint32_t wr_data;                      // same as GPO core data reg
}

class GpiCore {
   /* register map */
   enum {
      DATA_REG = 0 // data register
   };

   public: 
      GpiCore(uint32_t core_base_addr);      // Constructor
      ~GpiCore();                            // DeConstructor - not used
      /* methods */
      uint32_t read();                       // read a 32-bit word
      int read(int bit_pos)                  // read 1 bit 

   private:
      uint32_t base_addr;
}
```

In `gpio_core.cpp` file,
```cpp
GpoCore::GpoCore(uint32_t core_base_addr) {
   base_addr = core_base_addr;
   wr_data = 0;
}
GpoCore::~GpoCore() {}

void GpoCore::write(uint32_t data) {
   wr_data = data;
   io_write(base_addr, DATA_REG, wr_data);
}

void GpoCore::write(int bit_value, int bit_pos) {
   bit_write(wr_data, bit_pos, bit_value);
   io_write(base_addr, DATA_REG, wr_data);
}

GpiCore::GpiCore(uint32_t core_base_addr) {
   base_addr = core_base_addr;
}
GpiCore::~GpiCore() {}

uint32_t GpiCore::read() {
   return (io_read(base_addr, DATA_REG));
}

int GpiCore::read(int bit_pos) {
   uint32_t rd_data = io_read((base_addr, DATA_REG));
   return ((int) bit_read(rd_data, bit_pos));
}

```

The constructor stores the base address to the private section and clears the write data.
The first `write()` method updates the `wr_data` and then writes the word to GPO core’s data register
The second `write()` method updates just one bit in the core’s data register

### 12.2 Timer Core Driver
In `timer_core.h` file,
```cpp
class TimerCore {
   /* register map */
   enum {
      COUNTER_LOWER_REG = 0,                 // lower 32 bits of counter
      COUNTER_UPPER_REG = 1,                 // upper 32 bits of counter
      CTRL_REG = 2                           // control register
   };

   /* masks */
   enum {
      GO_FIELD  = 0x00000001,                 // bit 0 of ctrl_reg; enable
      CLR_FIELD = 0x00000002                  // bit 1 of ctrl_reg; clear
   };

   public: 
      TimerCore(uint32_t core_base_addr);      // Constructor
      ~TimerCore();                            // DeConstructor - not used

      /* methods */
      void pause();              // pause counter
      void go();                 // resume counter
      void clear();              // clear the counter to 0
      uint64_t read_tick();      // retrieve # clocks elapsed
      uint64_t read_time();      // read time elapsed (in microsecond)
      void sleep(uint64_t us);   // idle for us microseconds

   private:
      uint32_t base_addr;     
      uint32_t ctrl;                      // current state of ctrl_reg
}
```

In `timer_core.cpp` file,
```cpp
TimerCore::TimerCore(uint32_t core_base_addr) {
   base_addr = core_base_addr;
   ctrl = 0x01;
   io_write(base_addr, CTRL_REG, ctrl);   // enable the timer
}

TimerCore::~TimerCore() { }

void TimerCore::pause() {
   // reset enable bit to 0
   ctrl = ctrl & ~GO_FIELD;
   io_write(base_addr, CTRL_REG, ctrl);
}

void TimerCore::go() {
   // set enable bit to 1
   ctrl = ctrl | GO_FIELD;
   io_write(base_addr, CTRL_REG, ctrl);
}

void TimerCore::clear() {
   uint32_t wdata

   // write clear_bit to generate a 1-clock pulse
   // clear bit doesn not affect ctrl
   wdata = ctrl | CLR_FIELD;
   io_write(base_addr, CTRL_REG, wdata);
}

uint64_t TimerCore::read_tick(){
   uint32_t upper, lower;

   lower = (uint64_t) io_read(base_addr, COUNTER_LOWER_REG);
   upper = (uint64_t) io_read(base_addr, COUNTER_UPPER_REG);
   return ((uint64_t) (upper << 32) | lower);
}

uint64_t TimerCore::read_time() {
   // elapsed time in microseconds (SYS_FREQ in MHz)
   return (read_tick()/SYS_CLK_FREQ);
}

void TimerCore::sleep(uint64_t us) {
   uint64_t start_time, now;

   start_time = read_time();
   // busy waiting
   do {
      now = read_time();
   } while ((now - start_time) < us);
}

```

### 12.3 UART Core Driver
- `set_baud_rate(int baud)` sets the baud rate of the UART. When an instance is created, the constructor sets the default baud rate to 9600. The method can be invoked if a different baud rate is desired.
- `disp(const char *str)` transmits a string, which is expected to be displayed on the console.
- `disp(int n, int base, int len)` converts the number n into a string and transmits the string. The base parameter can be 2, 8, 10, or 16 and the len parameter specifies the number of digits (i.e., length of the string) to be displayed.
- `disp(int n, int base)` is an overloaded version in which the length is determined automatically.
- `disp(int n)` is another overloaded version in which the length is determined automatically and base 10 (i.e., decimal) is used.
- `disp(double f, int digit)` converts a floating-point number f into a string and transmits the string. The digit parameter specifies the number of digits in fraction portion.
- `disp(double f)` is an overloaded version in which the digit is set to be 3. The disp() method can be used as a primitive version of printf().

### 12.4 UART Core Driver


### 12.5 UART Core Driver

## 13. FPRO UTILITY ROUTINES AND DIRECTORY STRUCTURE
A bare metal system runs in a freestanding C environment and cannot access normal C libraries. To facilitate the software development, we develop a set of simple utility routines to access system time and to communicate with a
console. The definition and implementation of these routines are in `chu_init.h` and `chu_init.cpp`, respectively.

### 13.1 Minimal hardware requirements

# Vanilla FPRO System

<img src="./images/vanilla.png" /> <br>

- cpu: using MicroBlaze MCS in Vivado tool (IP Catalog)

<img src="./images/cpu_setting.png" /> <br>

## MicroBlaze MCS I/O bus

The I/O bus port has 30-bit byte addess space, from `0xc0000000` to `0xffffffff`, it contains the following signals:

- `IO_Address` (master to slave): 32-bit address and the location specified by IO_Address is a byte.
- `IO_Read_Data` (slave to master): 32-bit read data.
- `IO_Write_Data` (master to slave): 32-bit write data.
- `IO_Addr_Strobe` (master to slave): 1-bit control signal to indicate whether IO_Address is valid.
- `IO_Read_Strobe` (master to slave): 1-bit control signal associated with a read operation.
- `IO_Write_Strobe` (master to slave): 1-bit control signal to initiate a write operation.
- `IO_Byte_Enable` (master to slave): 4-bit control signal to indicate which bytes of IO_Write_Data are used in the write operation.
- `IO_Ready` (slave to master): 1-bit status signal from the slave to indicate whether the designated transaction is completed.

<img src="./images/bridge.png" /> <br>

For the Write Operation:  
- Step 1: The processor places the address and write data on `IO_Address` and `IO_Write_Data` lines and asserts the `IO_Addr_Strobe` and `IO_Write_Strobe` signals to initiate the operation.
- Step 2: The designated I/O peripheral processes the data.
- Step 3: After completion, it informs the processor by raising the `IO_Ready` signal.
- Step 4: The `IO_Byte_Enable` can be used if only part of the word is written.

For the Read Operation:  
- Step 1: The processor places the address on the `IO_Address` lines and asserts the `IO_Addr_Strobe` and `IO_Read_Strobe` signals to initiate the operation.
- Step 2: The designated I/O peripheral retrieves its internal data.
- Step 3: After completion, it places the read data on the `IO_Read_Data` lines and raises the IO_Ready signal.

The MCS I/O bus utilizes the `IO_Ready` signal to implement a handshaking protocol. A slave can hold `IO_Ready` low when the data is not ready and thus the bus can incorporate slow I/O devices into the system

```verilog
module chu_mcs_bridge #(
   parameter BRG_BASE = 32'hc000_0000  // default base address
)(
   // uBlaze MCS I/O bus
   input  logic         io_addr_strobe,      // not used
   input  logic         io_read_strobe,
   input  logic         io_write_strobe,
   input  logic [3:0]   io_byte_enable,
   input  logic [31:0]  io_address,
   input  logic [31:0]  io_write_data,
   output logic [31:0]  io_read_data,
   output logic         io_ready,

   // FPro bus
   output logic         fp_video_cs,
   output logic         fp_mmio_cs,
   output logic         fp_wr,
   output logic         fp_rd,
   output logic [20:0]  fp_addr,
   output logic [31:0]  fp_wr_data,
   input  logic [31:0]  fp_rd_data
);

   // signal declaration
   logic                mcs_bridge_en_w;
   logic [29:0]         word_addr_w;

   // body
   // address translation and coding
   // 2 LSBs are "00" due to word alignment
   assign word_addr_w     = io_address[31:2];
   assign mcs_bridge_en_w = (io_address[31:24] == BRG_BASE[31:24]);
   assign fp_video_cs     = (mcs_bridge_en_w && io_address[23] == 1);
   assign fp_mmio_cs      = (mcs_bridge_en_w && io_address[23] == 0);
   assign fp_addr         = word_addr_w[20:0];

   // control line conversion
   assign fp_wr           = io_write_strobe;
   assign fp_rd           = io_read_strobe;
   assign io_ready        = 1; // not used; transaction done in 1 clock

   // control line conversion
   assign fp_wr_data      = io_write_data;
   assign io_read_data    = fp_rd_data;

endmodule

```

- bits [31:24]: used to decode the FPro I/O module base address.
- bit  [23]: used to distinguish the two subsystems and generate the chipselect signals.
- bits [22:2]: used to identify an I/O register or a memory location in the MMIO and video subsystems. They form the 21-bit FPro address.
- bits [1:0]: not used because FPro system uses “word address.”


## 1. MicroBlaze MCS I/O bus  
MicroBlaze MCS can be instantiated with Vivado’s IP catalog utility.
- Set the memory size to 128 KB. This helps run larger programs.  
- Enable the I/O bus port of the I/O module. The bus port will be used to bridge the FPro bus.  
- De-select all other I/O peripherals. The I/O modules will be constructed from scratch in the MMIO subsystem. It is a good learning exercise and can maintain the portability.  

MCS does not support the AXI interface. It uses a simple I/O bus port, which is the access port of 
the I/O module, to communicate with external components. A 30-bit byte address space, from 0xc0000000 to 0xffffffff, is allocated for this purpose.  

The MCS I/O bus is a synchronous bus. In addition to the system clock and reset, it contains the following signals: 
- `IO_Address` (master to slave): It is a 32-bit address signal.
- `IO_Read_Data` (slave to master): It is a 32-bit signal carrying the read data.
- `IO_Write_Data` (master to slave). It is a 32-bit signal carrying the write data.
- `IO_Addr_Strobe` (master to slave). It is a 1-bit control signal to indicate whether IO_Address is valid.
- `IO_Read_Strobe` (master to slave). It is a 1-bit control signal associated with a read operation.
- `IO_Write_Strobe` (master to slave). It is a 1-bit control signal to initiate a write operation.
- `IO_Byte_Enable` (master to slave). It is a 4-bit control signal to indicate which bytes of IO_Write_Data are used in the write operation.
- `IO_Ready` (slave to master). It is a 1-bit status signal from the slave to indicate whether the designated transaction is completed. 
- 
## 2. Bridge  
## 3. FPro bus  
## 4. MMIO Sub-system  
### 4.1. Timer Core  
### 4.2. UART Core  
### 4.3. GPI Core  
### 4.4. GPO Core  
##  
