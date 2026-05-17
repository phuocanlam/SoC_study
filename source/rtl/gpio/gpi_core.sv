module gpi_core #(
    parameter DATA_WIDTH = 8
) (
    // System Control
    input  logic                    clk_i,
    input  logic                    rstn_i,
    // Core IF          
    input  logic                    cs_i,
    input  logic                    read_i,
    input  logic                    write_i,
    input  logic [4:0]              addr_i,
    input  logic [31:0]             wr_data_i,
    output logic [31:0]             rd_data_o,
    // External Port
    input  logic [DATA_WIDTH-1:0]   data_i
);
    //==============================================================//
    // Logic Declaration                                            //
    //==============================================================//
    logic [DATA_WIDTH-1:0]  buff_data_reg;

    //==============================================================//
    // Output buffer register                                       //
    //==============================================================//
    always_ff @(posedge clk_i or negedge rstn_i) begin
        if (!rstn_i) begin
            buff_data_reg <= 0;
        end else begin
            buff_data_reg <= data_i;
        end
    end

    //==============================================================//
    // Decoding                                                     //
    //==============================================================//
    // assign rd_data_o = {{(32-DATAWIDTH){1'b0}}, buff_data_reg};
    // assign rd_data_o = 32'(buff_data_reg);
    assign rd_data_o[DATA_WIDTH-1:0] = buff_data_reg;
    assign rd_data_o[31:DATA_WIDTH] = 0;

endmodule