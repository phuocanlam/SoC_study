`include "io_map.svh"

module mmio_sub_system #(
    parameter N_SW  = 16,
    parameter N_LED = 16 
)(
    input  logic                    clk_i,
    input  logic                    rstn_i,
    input  logic                    mmio_cs_i,
    input  logic                    mmio_wr_i,
    input  logic                    mmio_rd_i,
    input  logic [20:0]             mmio_addr_i,
    input  logic [31:0]             mmio_wr_data_i,
    output logic [31:0]             mmio_rd_data_o,

    // External UART port
    input  logic                    rx,
    output logic                    tx,
    // External GPO port
    output logic [N_LED-1:0]        led_o,
    // External GPI Port
    input  logic [N_SW-1:0]         sw_i
);
    //==============================================================//
    // Parameters                                                   //
    //==============================================================//
    logic [63:0]    core_cs_w;

    logic           core0_mem_rd_w, core0_mem_wr_w;
    logic [4:0]     core0_reg_addr_w;
    logic [31:0]    core0_wr_data_w, core0_rd_data_w;

    logic           core1_mem_rd_w, core1_mem_wr_w;
    logic [4:0]     core1_reg_addr_w;
    logic [31:0]    core1_wr_data_w, core1_rd_data_w;

    logic           core2_mem_rd_w, core2_mem_wr_w;
    logic [4:0]     core2_reg_addr_w;
    logic [31:0]    core2_wr_data_w, core2_rd_data_w;

    logic           core3_mem_rd_w, core3_mem_wr_w;
    logic [4:0]     core3_reg_addr_w;
    logic [31:0]    core3_wr_data_w, core3_rd_data_w;

    // logic           core4_mem_rd_w, core4_mem_wr_w;
    // logic [4:0]     core4_reg_addr_w;
    // logic [31:0]    core4_wr_data_w, core4_rd_data_w;

    //==============================================================//
    // Module Instantiation                                         //
    //==============================================================//
    mmio_controller dut (
        .clk_i(clk_i),
        .rstn_i(rstn_i),
        // FPro Bus
        .mmio_cs(mmio_cs_i),
        .mmio_wr(mmio_wr_i),
        .mmio_rd(mmio_rd_i),
        .mmio_addr(mmio_addr_i),
        .mmio_wr_data(mmio_wr_data_i),
        .mmio_rd_data(mmio_rd_data_o),
        // Slot chip select
        .slot_cs(core_cs_w),
        // Core 0: Timer
        .slot0_mem_rd(core0_mem_rd_w),
        .slot0_mem_wr(core0_mem_wr_w),
        .slot0_reg_addr(core0_reg_addr_w),
        .slot0_wr_data(core0_wr_data_w),
        .slot0_rd_data(core0_rd_data_w),
        // Core 1: UART
        .slot1_mem_rd(core1_mem_rd_w),
        .slot1_mem_wr(core1_mem_wr_w),
        .slot1_reg_addr(core1_reg_addr_w),
        .slot1_wr_data(core1_wr_data_w),
        .slot1_rd_data(core1_rd_data_w),
        // Core 2: GPO
        .slot2_mem_rd(core2_mem_rd_w),
        .slot2_mem_wr(core2_mem_wr_w),
        .slot2_reg_addr(core2_reg_addr_w),
        .slot2_wr_data(core2_wr_data_w),
        .slot2_rd_data(core2_rd_data_w),
        // Core 3: GPi
        .slot3_mem_rd(core3_mem_rd_w),
        .slot3_mem_wr(core3_mem_wr_w),
        .slot3_reg_addr(core3_reg_addr_w),
        .slot3_wr_data(core3_wr_data_w),
        .slot3_rd_data(core3_rd_data_w)    
    );

    // Instantiate Timer Core
    timer_core core0 (
        .clk_i(clk_i),
        .rstn_i(rstn_i),
        .cs_i(core_cs_w[`CORE0_SYS_TIMER]),
        .read_i(core0_mem_rd_w),
        .write_i(core0_mem_wr_w),
        .addr_i(core0_reg_addr_w),
        .wr_data_i(core0_wr_data_w),
        .rd_data_o(core0_rd_data_w)
    );

    // Instantiate UART Core
    uart_core #(.FIFO_DEPTH_BIT(`FIFO_DEPTH_BIT)) core1 (
    // System Control
        .clk_i(clk_i),
        .rstn_i(rstn_i),
    // Core IF
        .cs_i(core_cs_w[`CORE1_UART1]),
        .read_i(core1_mem_rd_w),
        .write_i(core1_mem_wr_w),
        .addr_i(core1_reg_addr_w),
        .wr_data_i(core1_wr_data_w),
        .rd_data_o(core1_rd_data_w),
    // External port
        .rx(rx),
        .tx(tx)
    );

    // Instantiate GPO Core
    gpo_core #(.DATA_WIDTH(`DATA_WIDTH)) core2 (
        .clk_i(clk_i),
        .rstn_i(rstn_i),
        .cs_i(core_cs_w[`CORE2_LED]),
        .read_i(core2_mem_rd_w),
        .write_i(core2_mem_wr_w),
        .addr_i(core2_reg_addr_w),
        .wr_data_i(core2_wr_data_w),
        .rd_data_o(core2_rd_data_w),
        // External port
        .data_o(led_o)
    );

    // Instantiate GPI Core
    gpi_core #(.DATA_WIDTH(`DATA_WIDTH)) core3 (
        .clk_i(clk_i),
        .rstn_i(rstn_i),
        .cs_i(core_cs_w[`CORE3_SW]),
        .read_i(core3_mem_rd_w),
        .write_i(core3_mem_wr_w),
        .addr_i(core3_reg_addr_w),
        .wr_data_i(core3_wr_data_w),
        .rd_data_o(core3_rd_data_w),
        // External port
        .data_i(sw_i)
    );

endmodule