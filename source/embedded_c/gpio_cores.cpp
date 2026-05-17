/*****************************************************************
 * @file gpio_cores.cpp
 *
 * @brief Implementation of simple i/o related cores
 ********************************************************************/

 #include "gpio_cores.h"

 
/*
#define io_write(base_addr, offset, data) \
        (*(volatile uint32_t *)((uint32_t)(base_addr) + ((uint32_t)(offset) << 2)) = (uint32_t)(data))
#define io_read(base_addr, offset) \
        (*(volatile uint32_t *)((uint32_t)(base_addr) + ((uint32_t)(offset) << 2)))
#define bit_read(data, n)   (((data) >> (n)) & 1U)
*/

/**********************************************************************
 * GpiCore Implementation
 **********************************************************************/
// Constructor: Lưu trữ địa chỉ vật lý của IP Core
GpiCore::GpiCore(uint32_t core_base_addr) {
   base_addr = core_base_addr;
}
// Destructor
GpiCore::~GpiCore() { 
}

// 
uint32_t GpiCore::read(){
   // base_addr + DATA_REG (offset = 0)
   return (io_read(base_addr, DATA_REG));
}

// 
int GpiCore::read(int bit_pos){
   uint32_t rd_data = io_read(base_addr, DATA_REG);
   return ((int) bit_read(rd_data, bit_pos));
}
 /**********************************************************************
 * GpoCore Implementation 
 **********************************************************************/
// Constructor
GpoCore::GpoCore(uint32_t core_base_addr) {
    base_addr = core_base_addr;
    wr_data = 0;              // Khởi tạo shadow register (bản sao phần mềm) bằng 0
    //write(wr_data);           // Ghi số 0 xuống phần cứng để đồng bộ trạng thái ban đầu (tắt hết)
}

GpoCore::~GpoCore(){
}

void GpoCore::write(uint32_t data) {
   wr_data = data;
   io_write(base_addr, DATA_REG, wr_data);
}


void GpoCore::write(int bit_value, int bit_pos) {
    bit_write(wr_data, bit_pos, bit_value);
    // Ghi lại toàn bộ 32-bit của shadow register xuống phần cứng
    io_write(base_addr, DATA_REG, wr_data);
}