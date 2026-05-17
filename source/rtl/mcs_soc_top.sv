module mcs_soc_top #(
    parameter BRG_BASE      = 32'hc000_0000,
    parameter DATA_WIDTH    = 16,
    parameter N_LED         = 16,
    parameter N_SW          = 16
) (
    input logic                     clk_i,
    input logic                     rstn_i,
    // switches and LEDs
    input  logic [DATA_WIDTH-1:0]   sw_i,
    output logic [DATA_WIDTH-1:0]   led_o,
    // uart
    input  logic                    rx,
    output logic                    tx  
);  
    //==============================================================//
    // Logic Declaration                                            //
    //==============================================================//
    // MCS IO bus
    logic               io_addr_strobe;
    logic               io_read_strobe;
    logic               io_write_strobe;
    logic [3:0]         io_byte_enable;
    logic [31:0]        io_address;
    logic [31:0]        io_write_data;
    logic [31:0]        io_read_data;
    logic               io_ready;
    logic               cpu_reset;

    // bridge
    logic               fpbus_video_cs;
    logic               fpbus_mmio_cs;
    logic               fpbus_wr;
    logic               fpbus_rd;
    logic [20:0]        fpbus_addr;
    logic [31:0]        fpbus_wr_data;
    logic [31:0]        fpbus_rd_data;

    assign cpu_reset = !rstn_i;

    //instantiate uBlaze MCS
    cpu cpu_unit (
        .Clk(clk_i),                        // input wire Clk
        .Reset(cpu_reset),                    // input wire Reset
        .IO_addr_strobe(io_addr_strobe),    // output wire IO_addr_strobe
        .IO_address(io_address),            // output wire [31 : 0] IO_address
        .IO_byte_enable(io_byte_enable),    // output wire [3 : 0] IO_byte_enable
        .IO_read_data(io_read_data),        // input wire [31 : 0] IO_read_data
        .IO_read_strobe(io_read_strobe),    // output wire IO_read_strobe
        .IO_ready(io_ready),                // input wire IO_ready
        .IO_write_data(io_write_data),      // output wire [31 : 0] IO_write_data
        .IO_write_strobe(io_write_strobe)   // output wire IO_write_strobe
    );

    // instantiate bridge
    mcs_bridge #(.BRG_BASE(BRG_BASE)) bridge_unit (
        .io_addr_strobe(io_addr_strobe),  
        .io_read_strobe(io_read_strobe),
        .io_write_strobe(io_write_strobe),
        .io_byte_enable(io_byte_enable),
        .io_address(io_address),
        .io_write_data(io_write_data),
        .io_read_data(io_read_data),
        .io_ready(io_ready),
        .fpbus_video_cs(),
        .fpbus_mmio_cs(fpbus_mmio_cs),
        .fpbus_wr(fpbus_wr),
        .fpbus_rd(fpbus_rd),
        .fpbus_addr(fpbus_addr),
        .fpbus_wr_data(fpbus_wr_data),
        .fpbus_rd_data(fpbus_rd_data)
    );

    // instantiated i/o subsystem
    mmio_sub_system #(.N_SW(N_SW),.N_LED(N_LED)) mmio_subsys_unit (
        .clk_i(clk_i),
        .rstn_i(rstn_i),
        .mmio_cs_i(fpbus_mmio_cs),
        .mmio_wr_i(fpbus_wr),
        .mmio_rd_i(fpbus_rd),
        .mmio_addr_i(fpbus_addr),
        .mmio_wr_data_i(fpbus_wr_data),
        .mmio_rd_data_o(fpbus_rd_data),
        .rx(rx),
        .tx(tx),
        .led_o(led_o),
        .sw_i(sw_i)
    );
endmodule