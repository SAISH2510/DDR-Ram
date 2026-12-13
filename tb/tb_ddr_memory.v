`timescale 1ns/1ps

module tb_ddr_memory;

    parameter DATA_WIDTH = 32;

    reg clk;
    reg rst;

    // DDR write inputs
    reg [31:0] write_rise;
    reg [31:0] write_fall;
    reg write_valid;
    wire write_ready;

    // DDR read inputs
    reg [31:0] read_rise;
    reg [31:0] read_fall;
    reg read_valid;

    // DDR memory interface
    wire [31:0] ddr_write_rise;
    wire [31:0] ddr_write_fall;
    wire [63:0] ddr_write_data;
    wire ddr_write_valid;
    reg ddr_write_ready;

    wire [63:0] ddr_read_data;
    wire ddr_read_valid;
    reg ddr_read_ready;

    // Address signals
    reg [7:0] write_address;
    reg [7:0] read_address;

    // Behavioral memory
    reg [63:0] memory [0:255];

    integer i;

    // DUT
    ddr_interface #(
        .DATA_WIDTH(32)
    ) dut (
        .clk(clk),
        .rst(rst),

        .write_rise(write_rise),
        .write_fall(write_fall),
        .write_valid(write_valid),
        .write_ready(write_ready),

        .read_rise(read_rise),
        .read_fall(read_fall),
        .read_valid(read_valid),

        .ddr_write_rise(ddr_write_rise),
        .ddr_write_fall(ddr_write_fall),
        .ddr_write_data(ddr_write_data),
        .ddr_write_valid(ddr_write_valid),
        .ddr_write_ready(ddr_write_ready),

        .ddr_read_data(ddr_read_data),
        .ddr_read_valid(ddr_read_valid),
        .ddr_read_ready(ddr_read_ready)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Memory write operation
    always @(posedge clk) begin
        if (ddr_write_valid && ddr_write_ready) begin
            memory[write_address] <= ddr_write_data;

            $display("MEMORY WRITE: Address = %h, Data = %h",
                     write_address, ddr_write_data);
        end
    end

    initial begin

        $dumpfile("ddr_memory.vcd");
        $dumpvars(0, tb_ddr_memory);

        clk = 0;
        rst = 1;

        write_rise = 0;
        write_fall = 0;
        write_valid = 0;
        write_address = 0;

        read_rise = 0;
        read_fall = 0;
        read_valid = 0;
        read_address = 0;

        ddr_write_ready = 1;
        ddr_read_ready = 1;

        for (i = 0; i < 256; i = i + 1)
            memory[i] = 0;

        repeat(3) @(negedge clk);
        rst = 0;

        // --------------------------------
        // TEST 1: WRITE DDR DATA
        // --------------------------------

        $display("\nTEST 1: DDR WRITE");

        write_address = 8'h05;

        write_rise = 32'h00000011;
        write_fall = 32'h00000012;

        @(negedge clk);
        write_valid = 1;

        @(posedge clk);
        #1;
        write_valid = 0;

        wait(ddr_write_valid == 1);

        @(negedge clk);
        #1;

        $display("DDR WRITE DATA = %h", ddr_write_data);

        if (ddr_write_data !== 64'h00000012_00000011)
            $fatal(1, "DDR WRITE DATA MISMATCH");

        wait(ddr_write_valid == 0);

        // Allow memory write to complete
        @(negedge clk);

        if (memory[8'h05] !== 64'h00000012_00000011)
            $fatal(1, "MEMORY WRITE FAILED");

        $display("TEST 1 PASSED: Data stored at address 05");


        // --------------------------------
        // TEST 2: READ FROM SAME ADDRESS
        // --------------------------------

        $display("\nTEST 2: DDR READ");

        read_address = 8'h05;

        // Get stored 64-bit data
        read_rise = memory[read_address][31:0];
        read_fall = memory[read_address][63:32];

        $display("MEMORY READ: Address = %h, Data = %h",
                 read_address, memory[read_address]);

        @(negedge clk);
        read_valid = 1;

        @(posedge clk);
        #1;
        read_valid = 0;

        wait(ddr_read_valid == 1);

        #1;

        $display("DDR READ DATA = %h", ddr_read_data);

        if (ddr_read_data !== 64'h00000012_00000011)
            $fatal(1, "DDR READ DATA MISMATCH");

        $display("TEST 2 PASSED: Correct data read from address 05");

        $display("\nALL DDR MEMORY TESTS PASSED");

        #20;
        $finish;

    end

endmodule