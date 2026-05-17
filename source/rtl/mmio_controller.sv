module mmio_controller (
    // FPro bus 
    input  logic         clk_i,
    input  logic         rstn_i,
    input  logic         mmio_cs,
    input  logic         mmio_wr,
    input  logic         mmio_rd,
    input  logic [20:0]  mmio_addr,
    input  logic [31:0]  mmio_wr_data,
    output logic [31:0]  mmio_rd_data,

    // Slot chip select
    output logic [63:0]  slot_cs,

    // Core 0 interface - Timer Core
    output logic         slot0_mem_rd,
    output logic         slot0_mem_wr,
    output logic [4:0]   slot0_reg_addr,
    input  logic [31:0]  slot0_rd_data, 
    output logic [31:0]  slot0_wr_data, 

    // Core 1 interface - UART Core
    output logic         slot1_mem_rd,
    output logic         slot1_mem_wr,
    output logic [4:0]   slot1_reg_addr,
    input  logic [31:0]  slot1_rd_data, 
    output logic [31:0]  slot1_wr_data, 

    // Core 2 interface - GPI Core
    output logic         slot2_mem_rd,
    output logic         slot2_mem_wr,
    output logic [4:0]   slot2_reg_addr,
    input  logic [31:0]  slot2_rd_data, 
    output logic [31:0]  slot2_wr_data, 

    // Core 3 interface - GPO Core
    output logic         slot3_mem_rd,
    output logic         slot3_mem_wr,
    output logic [4:0]   slot3_reg_addr,
    input  logic [31:0]  slot3_rd_data,
    output logic [31:0]  slot3_wr_data
);

    // =========================================================
    // Address decode
    // =========================================================
    logic [5:0] slot_addr;
    logic [4:0] reg_addr;

    assign slot_addr = mmio_addr[10:5];
    assign reg_addr  = mmio_addr[4:0];

    // =========================================================
    // Slot chip select (one-hot)
    // address decoding for core access
    // =========================================================
    always_comb begin
        slot_cs = 0;
        if (mmio_cs) begin
            slot_cs[slot_addr] = 1;
        end
    end

    // =========================================================
    // Broadcast + gating
    // =========================================================

    // Slot 0
    assign slot0_mem_rd   = mmio_rd & slot_cs[0];
    assign slot0_mem_wr   = mmio_wr & slot_cs[0];
    assign slot0_reg_addr = reg_addr;
    assign slot0_wr_data  = mmio_wr_data;

    // Slot 1
    assign slot1_mem_rd   = mmio_rd & slot_cs[1];
    assign slot1_mem_wr   = mmio_wr & slot_cs[1];   
    assign slot1_reg_addr = reg_addr;
    assign slot1_wr_data  = mmio_wr_data;

    // Slot 2
    assign slot2_mem_rd   = mmio_rd & slot_cs[2];
    assign slot2_mem_wr   = mmio_wr & slot_cs[2];
    assign slot2_reg_addr = reg_addr;
    assign slot2_wr_data  = mmio_wr_data;

    // Slot 3
    assign slot3_mem_rd   = mmio_rd & slot_cs[3];
    assign slot3_mem_wr   = mmio_wr & slot_cs[3];
    assign slot3_reg_addr = reg_addr;
    assign slot3_wr_data  = mmio_wr_data;

    // =========================================================
    // Read data mux
    // =========================================================
    always_comb begin
        mmio_rd_data = 32'h0;

        if (mmio_cs && mmio_rd) begin
            case (slot_addr)
                6'd0: mmio_rd_data = slot0_rd_data;
                6'd1: mmio_rd_data = slot1_rd_data;
                6'd2: mmio_rd_data = slot2_rd_data;
                6'd3: mmio_rd_data = slot3_rd_data;
                default: mmio_rd_data = 32'h0;
            endcase
        end
    end

endmodule