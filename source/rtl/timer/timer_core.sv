//======================================================================//
// Timer Core register:                                                 //
// 00   |    16-bit      |       16-bit      | Read (32-LSB of counter) //
// 01   |                |       16-bit      | Read (16-MSB of counter  //
// 10   |                |    |clear|go/pause| Control                  //
//                            |bit_1|   bit0 |
//======================================================================//

module timer_core (
    // System Control
    input  logic        clk_i,
    input  logic        rstn_i,
    // Core IF
    input  logic        cs_i,
    input  logic        read_i,
    input  logic        write_i,
    input  logic [4:0]  addr_i,
    input  logic [31:0] wr_data_i,
    output logic [31:0] rd_data_o
);
    // Signal declaration
    logic [47:0]    counter_reg;
    logic           clear_w, go_w;
    logic           wr_ena;
    logic           ctrl_reg;

    //
    always_ff @(posedge clk_i or negedge rstn_i) begin
        if (!rstn_i) begin
            counter_reg <= 0;
        end else if (clear_w) begin
            counter_reg <= 0;
        end else if (go_w) begin
            counter_reg <= counter_reg + 1;
        end
    end

    // =
    always_ff @(posedge clk_i or negedge rstn_i) begin
        if (!rstn_i) begin
            ctrl_reg <= 0;
        end else if (wr_ena) begin
            ctrl_reg <= wr_data_i[0];
        end
    end

    assign wr_ena   = write_i && cs_i && (addr_i[1:0] == 2'b10);
    assign clear_w  = wr_ena && wr_data_i[1];
    assign go_w     = ctrl_reg;

    assign rd_data_o = (addr_i[0] == 0) ? counter_reg[31:0] : {16'h0000, counter_reg[47:32]};

endmodule