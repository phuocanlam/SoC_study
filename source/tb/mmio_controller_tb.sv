// `timescale 1ns / 1ps

module mmio_controller_tb();

    // Parameters
    localparam CLK_PERIOD = 10;

    // Signals
    logic         clk;
    logic         reset;
    logic         mmio_cs;
    logic         mmio_wr;
    logic         mmio_rd;
    logic [20:0]  mmio_addr;
    logic [31:0]  mmio_wr_data;
    logic [31:0]  mmio_rd_data;
    logic [63:0]  slot_cs; 

    //
    logic [31:0]  slot0_rd_data, slot1_rd_data, slot2_rd_data, slot3_rd_data;
    
    // Core interfaces 
    logic         s0_rd, s0_wr, s1_rd, s1_wr, s2_rd, s2_wr, s3_rd, s3_wr;
    logic [4:0]   s0_addr, s1_addr, s2_addr, s3_addr;
    logic [31:0]  s0_wd, s1_wd, s2_wd, s3_wd;

    // DUT Instance
    mmio_controller dut (
        .*, // Kết nối tự động các tên trùng khớp
        .slot0_mem_rd(s0_rd), .slot0_mem_wr(s0_wr), .slot0_reg_addr(s0_addr), .slot0_wr_data(s0_wd),
        .slot1_mem_rd(s1_rd), .slot1_mem_wr(s1_wr), .slot1_reg_addr(s1_addr), .slot1_wr_data(s1_wd),
        .slot2_mem_rd(s2_rd), .slot2_mem_wr(s2_wr), .slot2_reg_addr(s2_addr), .slot2_wr_data(s2_wd),
        .slot3_mem_rd(s3_rd), .slot3_mem_wr(s3_wr), .slot3_reg_addr(s3_addr), .slot3_wr_data(s3_wd)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // 
    task mmio_write(input [5:0] slot, input [4:0] reg_a, input [31:0] data);
        begin
            @(negedge clk);
            mmio_cs = 1;
            mmio_wr = 1;
            mmio_rd = 0;
            mmio_addr = {10'b0, slot, reg_a};
            mmio_wr_data = data;
            @(negedge clk);
            mmio_cs = 0;
            mmio_wr = 0;
        end
    endtask

    // 
    task mmio_read(input [5:0] slot, input [4:0] reg_a);
        begin
            @(negedge clk);
            mmio_cs = 1;
            mmio_wr = 0;
            mmio_rd = 1;
            mmio_addr = {10'b0, slot, reg_a};
            @(negedge clk);
            mmio_cs = 0;
            mmio_rd = 0;
        end
    endtask

    // Stimulus
    initial begin
        // Initialize
        reset = 1;
        mmio_cs = 0; mmio_wr = 0; mmio_rd = 0;
        mmio_addr = 0; mmio_wr_data = 0;
        slot0_rd_data = 32'hAAAA_0000;
        slot1_rd_data = 32'hBBBB_1111;
        slot2_rd_data = 32'hCCCC_2222;
        slot3_rd_data = 32'hDDDD_3333;

        #(CLK_PERIOD * 2);
        reset = 0;

        // --- TEST 1 ---
        $display("Testing Write to Slot 1...");
        mmio_write(6'd1, 5'd0, 32'h1234_5678);
        $display("Testing Write to Slot 1...");
        mmio_read(6'd0, 5'd0);
        
        // --- TEST 2 ---
        $display("Testing Read from Slot 0...");
        mmio_read(6'd2, 5'd2);
        
        // --- TEST 3 ---
        $display("Testing Read from Slot 3...");
        mmio_read(6'd3, 5'd10);
        // --- TEST 4 ---
        $display("Testing Read from Slot 3...");
        mmio_read(6'd4, 5'd10);

        // --- TEST 5 ---
        @(negedge clk);
        mmio_cs = 0;
        
        #(CLK_PERIOD * 5);
        $display("Simulation Finished.");
        $finish;
    end

endmodule