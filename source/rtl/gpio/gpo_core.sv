module gpo_core #(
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
    output logic [DATA_WIDTH-1:0]   data_o
);
    //==============================================================//
    // Logic Declaration                                            //
    //==============================================================//
    logic [DATA_WIDTH-1:0]  buff_data_reg;
    logic                   wr_en;

    //==============================================================//
    // Output buffer register                                       //
    //==============================================================//
    always_ff @(posedge clk_i or negedge rstn_i) begin
        if (!rstn_i) begin
            buff_data_reg <= 0;
        end else begin
            if (wr_en) begin
                buff_data_reg <= wr_data_i[DATA_WIDTH-1:0];
            end
        end
    end

    //==============================================================//
    // Decoding                                                     //
    //==============================================================//
    assign wr_en = write_i && cs_i;

    //==============================================================//
    // Core READ Interface                                          //
    //==============================================================//
    assign rd_data_o = 0;

    //==============================================================//
    // External Output                                              //
    //==============================================================//
    assign data_o = buff_data_reg;

endmodule