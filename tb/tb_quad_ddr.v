`timescale 1ns/1ps

module tb_quad_ddr_top;

    parameter ADDR_WIDTH = 14;
    parameter DATA_WIDTH = 64;

    reg clk;
    reg rst;

    // =========================================
    // CHANNEL 0
    // =========================================

    reg ch0_write_en, ch0_read_en;
    reg [ADDR_WIDTH-1:0] ch0_address;
    reg [DATA_WIDTH-1:0] ch0_write_data;

    wire ch0_ready;
    wire [DATA_WIDTH-1:0] ch0_read_data;
    wire ch0_read_valid, ch0_write_done;

    // =========================================
    // CHANNEL 1
    // =========================================

    reg ch1_write_en, ch1_read_en;
    reg [ADDR_WIDTH-1:0] ch1_address;
    reg [DATA_WIDTH-1:0] ch1_write_data;

    wire ch1_ready;
    wire [DATA_WIDTH-1:0] ch1_read_data;
    wire ch1_read_valid, ch1_write_done;

    // =========================================
    // CHANNEL 2
    // =========================================

    reg ch2_write_en, ch2_read_en;
    reg [ADDR_WIDTH-1:0] ch2_address;
    reg [DATA_WIDTH-1:0] ch2_write_data;

    wire ch2_ready;
    wire [DATA_WIDTH-1:0] ch2_read_data;
    wire ch2_read_valid, ch2_write_done;

    // =========================================
    // CHANNEL 3
    // =========================================

    reg ch3_write_en, ch3_read_en;
    reg [ADDR_WIDTH-1:0] ch3_address;
    reg [DATA_WIDTH-1:0] ch3_write_data;

    wire ch3_ready;
    wire [DATA_WIDTH-1:0] ch3_read_data;
    wire ch3_read_valid, ch3_write_done;

    // =========================================
    // EXPECTED DATA
    // =========================================

    reg [63:0] expected [0:3];

    reg [3:0] write_seen;
    reg [3:0] read_seen;

    integer timeout_count;

    // =========================================
    // DUT
    // =========================================

    quad_ddr_top DUT (

        .clk(clk),
        .rst(rst),

        .ch0_write_en(ch0_write_en),
        .ch0_read_en(ch0_read_en),
        .ch0_address(ch0_address),
        .ch0_write_data(ch0_write_data),
        .ch0_ready(ch0_ready),
        .ch0_read_data(ch0_read_data),
        .ch0_read_valid(ch0_read_valid),
        .ch0_write_done(ch0_write_done),

        .ch1_write_en(ch1_write_en),
        .ch1_read_en(ch1_read_en),
        .ch1_address(ch1_address),
        .ch1_write_data(ch1_write_data),
        .ch1_ready(ch1_ready),
        .ch1_read_data(ch1_read_data),
        .ch1_read_valid(ch1_read_valid),
        .ch1_write_done(ch1_write_done),

        .ch2_write_en(ch2_write_en),
        .ch2_read_en(ch2_read_en),
        .ch2_address(ch2_address),
        .ch2_write_data(ch2_write_data),
        .ch2_ready(ch2_ready),
        .ch2_read_data(ch2_read_data),
        .ch2_read_valid(ch2_read_valid),
        .ch2_write_done(ch2_write_done),

        .ch3_write_en(ch3_write_en),
        .ch3_read_en(ch3_read_en),
        .ch3_address(ch3_address),
        .ch3_write_data(ch3_write_data),
        .ch3_ready(ch3_ready),
        .ch3_read_data(ch3_read_data),
        .ch3_read_valid(ch3_read_valid),
        .ch3_write_done(ch3_write_done)

    );

    // =========================================
    // CLOCK
    // =========================================

    always #5 clk = ~clk;

    // =========================================
    // MAIN TEST
    // =========================================

    initial begin

        $dumpfile("quad_ddr_parallel.vcd");
        $dumpvars(0, tb_quad_ddr_top);

        clk = 0;
        rst = 1;

        // Initialize requests

        ch0_write_en = 0;
        ch0_read_en = 0;
        ch0_address = 0;
        ch0_write_data = 0;

        ch1_write_en = 0;
        ch1_read_en = 0;
        ch1_address = 0;
        ch1_write_data = 0;

        ch2_write_en = 0;
        ch2_read_en = 0;
        ch2_address = 0;
        ch2_write_data = 0;

        ch3_write_en = 0;
        ch3_read_en = 0;
        ch3_address = 0;
        ch3_write_data = 0;

        expected[0] = 64'h00000012_00000011;
        expected[1] = 64'h00000022_00000021;
        expected[2] = 64'h00000032_00000031;
        expected[3] = 64'h00000042_00000041;

        repeat(3) @(negedge clk);
        rst = 0;

        // =====================================
        // TEST 1: SIMULTANEOUS FOUR-CHANNEL WRITE
        // =====================================

        $display("\n====================================");
        $display("TEST 1: SIMULTANEOUS DDR WRITES");
        $display("====================================");

        wait(ch0_ready && ch1_ready &&
             ch2_ready && ch3_ready);

        @(negedge clk);

        // CH0
        ch0_address = 14'h0005;
        ch0_write_data = expected[0];
        ch0_write_en = 1;

        // CH1
        ch1_address = 14'h0006;
        ch1_write_data = expected[1];
        ch1_write_en = 1;

        // CH2
        ch2_address = 14'h0007;
        ch2_write_data = expected[2];
        ch2_write_en = 1;

        // CH3
        ch3_address = 14'h0008;
        ch3_write_data = expected[3];
        ch3_write_en = 1;

        @(posedge clk);
        #1;

        ch0_write_en = 0;
        ch1_write_en = 0;
        ch2_write_en = 0;
        ch3_write_en = 0;

        // Wait for all four write completions

        write_seen = 0;
        timeout_count = 0;

        while (write_seen != 4'b1111 &&
               timeout_count < 100) begin

            @(negedge clk);

            write_seen[0] = write_seen[0] | ch0_write_done;
            write_seen[1] = write_seen[1] | ch1_write_done;
            write_seen[2] = write_seen[2] | ch2_write_done;
            write_seen[3] = write_seen[3] | ch3_write_done;

            timeout_count = timeout_count + 1;

        end

        if (write_seen != 4'b1111)
            $fatal(1, "WRITE TIMEOUT: Not all channels completed");

        $display("CH0 WRITE COMPLETED");
        $display("CH1 WRITE COMPLETED");
        $display("CH2 WRITE COMPLETED");
        $display("CH3 WRITE COMPLETED");

        $display("TEST 1 PASSED");


        // =====================================
        // TEST 2: SIMULTANEOUS FOUR-CHANNEL READ
        // =====================================

        $display("\n====================================");
        $display("TEST 2: SIMULTANEOUS DDR READS");
        $display("====================================");

        wait(ch0_ready && ch1_ready &&
             ch2_ready && ch3_ready);

        @(negedge clk);

        ch0_address = 14'h0005;
        ch1_address = 14'h0006;
        ch2_address = 14'h0007;
        ch3_address = 14'h0008;

        ch0_read_en = 1;
        ch1_read_en = 1;
        ch2_read_en = 1;
        ch3_read_en = 1;

        @(posedge clk);
        #1;

        ch0_read_en = 0;
        ch1_read_en = 0;
        ch2_read_en = 0;
        ch3_read_en = 0;

        // Wait for all four read responses

        read_seen = 0;
        timeout_count = 0;

        while (read_seen != 4'b1111 &&
               timeout_count < 100) begin

            @(negedge clk);

            if (ch0_read_valid && !read_seen[0]) begin
                if (ch0_read_data !== expected[0])
                    $fatal(1, "CH0 READ MISMATCH: %h",
                           ch0_read_data);

                $display("CH0 READ: %h", ch0_read_data);
                read_seen[0] = 1;
            end

            if (ch1_read_valid && !read_seen[1]) begin
                if (ch1_read_data !== expected[1])
                    $fatal(1, "CH1 READ MISMATCH: %h",
                           ch1_read_data);

                $display("CH1 READ: %h", ch1_read_data);
                read_seen[1] = 1;
            end

            if (ch2_read_valid && !read_seen[2]) begin
                if (ch2_read_data !== expected[2])
                    $fatal(1, "CH2 READ MISMATCH: %h",
                           ch2_read_data);

                $display("CH2 READ: %h", ch2_read_data);
                read_seen[2] = 1;
            end

            if (ch3_read_valid && !read_seen[3]) begin
                if (ch3_read_data !== expected[3])
                    $fatal(1, "CH3 READ MISMATCH: %h",
                           ch3_read_data);

                $display("CH3 READ: %h", ch3_read_data);
                read_seen[3] = 1;
            end

            timeout_count = timeout_count + 1;

        end

        if (read_seen != 4'b1111)
            $fatal(1, "READ TIMEOUT: Not all channels responded");

        $display("\nTEST 2 PASSED");

        // =====================================
        // FINAL RESULT
        // =====================================

        $display("\n====================================");
        $display("ALL FOUR CHANNELS VERIFIED");
        $display("SIMULTANEOUS WRITE AND READ PASSED");
        $display("====================================");

        #30;
        $finish;

    end

endmodule