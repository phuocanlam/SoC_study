//=============================================================-//
// mcs_bridge.sv                                                //
//                                                              //
//==============================================================//

module mcs_bridge #(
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
   output logic         fpbus_video_cs,
   output logic         fpbus_mmio_cs,
   output logic         fpbus_wr,
   output logic         fpbus_rd,
   output logic [20:0]  fpbus_addr,
   output logic [31:0]  fpbus_wr_data,
   input  logic [31:0]  fpbus_rd_data
);
    //=============================================================-//
    //                  Signal Declaration                          //
    //==============================================================//
    logic           mcs_bridge_en_w;
    logic [29:0]    word_addr_w;
    //=============================================================-//
    //                      Output                                  //
    // address translation and coding                               //
    // 2 LSBs are "00" due to word alignment                        //
    //==============================================================//
    assign word_addr_w      = io_address[31:2];
    assign mcs_bridge_en_w  = (io_address[31:24] == BRG_BASE[31:24]);
    assign fpbus_mmio_cs    = (mcs_bridge_en_w && (io_address[23] == 0));
    assign fpbus_video_cs   = (mcs_bridge_en_w && (io_address[23] == 1));
    assign fpbus_addr       = word_addr_w[20:0];
    assign fpbus_wr         = io_write_strobe;
    assign fpbus_rd         = io_read_strobe;
    assign fpbus_wr_data    = io_write_data;

    assign io_ready         = 1; // not used, transaction done in 1 clock
    assign io_read_data     = fpbus_rd_data;

endmodule