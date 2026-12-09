`timescale 1ns/1ps

module tb_ddr_interface;

    parameter DATA_WIDTH = 32;

    reg clk;
    reg rst;

    reg [DATA_WIDTH-1:0] write_rise;
    reg [DATA_WIDTH-1:0] write_fall;

    reg [DATA_WIDTH-1:0] read_rise;
    reg [DATA_WIDTH-1:0] read_fall;

    wire [DATA_WIDTH-1:0] ddr_write_rise;
    wire [DATA_WIDTH-1:0] ddr_write_fall;

    wire [2*DATA_WIDTH-1:0] ddr_write_data;
    wire [2*DATA_WIDTH-1:0] ddr_read_data;

    integer test_count;

    // DUT
    ddr_interface #(
        .DATA_WIDTH(DATA_WIDTH)
    ) DUT (
        .clk(clk),
        .rst(rst),

        .write_rise(write_rise),
        .write_fall(write_fall),

        .read_rise(read_rise),
        .read_fall(read_fall),

        .ddr_write_rise(ddr_write_rise),
        .ddr_write_fall(ddr_write_fall),

        .ddr_write_data(ddr_write_data),
        .ddr_read_data(ddr_read_data)
    );

    // Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Waveform
    initial begin
        $dumpfile("verification/waveforms/ddr_interface_wave.vcd");
        $dumpvars(0, tb_ddr_interface);
    end

    initial begin

        rst = 1'b1;

        write_rise = 0;
        write_fall = 0;

        read_rise = 0;
        read_fall = 0;

        test_count = 0;

        repeat (3) @(negedge clk);

        rst = 1'b0;

        // TEST 1: Rising-edge write capture

        @(negedge clk);

        write_rise = 32'hAAAAAAAA;

        @(posedge clk);
        #1;

        if (ddr_write_rise !== 32'hAAAAAAAA) begin
            $display("FAIL: Rising-edge write capture");
            $fatal;
        end

        test_count = test_count + 1;

        $display("PASS: Rising-edge write capture");

        // TEST 2: Falling-edge write capture

        @(negedge clk);

        write_fall = 32'h55555555;

        #1;

        if (ddr_write_fall !== 32'h55555555) begin
            $display("FAIL: Falling-edge write capture");
            $fatal;
        end

        test_count = test_count + 1;

        $display("PASS: Falling-edge write capture");

        // TEST 3: Combined DDR write data

        #1;

        if (ddr_write_data !== 64'h55555555AAAAAAAA) begin
            $display("FAIL: Combined DDR write data");
            $display("Expected: 55555555AAAAAAAA");
            $display("Received: %h", ddr_write_data);
            $fatal;
        end

        test_count = test_count + 1;

        $display("PASS: Combined DDR write data");

        // TEST 4: Rising-edge read capture

        @(negedge clk);

        read_rise = 32'h12345678;

        @(posedge clk);
        #1;

        if (ddr_read_data[31:0] !== 32'h12345678) begin
            $display("FAIL: Rising-edge read capture");
            $fatal;
        end

        test_count = test_count + 1;

        $display("PASS: Rising-edge read capture");

        // TEST 5: Falling-edge read capture

        @(negedge clk);

        read_fall = 32'h87654321;

        #1;

        if (ddr_read_data[63:32] !== 32'h87654321) begin
            $display("FAIL: Falling-edge read capture");
            $fatal;
        end

        test_count = test_count + 1;

        $display("PASS: Falling-edge read capture");

        // TEST 6: Combined DDR read data

        if (ddr_read_data !== 64'h8765432112345678) begin
            $display("FAIL: Combined DDR read data");
            $display("Expected: 8765432112345678");
            $display("Received: %h", ddr_read_data);
            $fatal;
        end

        test_count = test_count + 1;

        $display("PASS: Combined DDR read data");

        // TEST 7: Continuous alternating edge transfers

        repeat (5) begin

            @(negedge clk);

            write_rise = $random;
            write_fall = $random;

            @(posedge clk);
            #1;

            if (ddr_write_rise !== write_rise) begin
                $display("FAIL: Continuous rising-edge transfer");
                $fatal;
            end

            #1;

            if (ddr_write_fall !== write_fall) begin
                $display("FAIL: Continuous falling-edge transfer");
                $fatal;
            end

            test_count = test_count + 1;

        end

        $display("PASS: Continuous DDR transfers");

        // FINAL RESULT

        $display("\n================================");
        $display(" DDR INTERFACE TESTS PASSED");
        $display(" Successful tests: %0d", test_count);
        $display("================================");

        #20;
        $finish;

    end

    initial begin
        #10000;
        $display("ERROR: DDR interface simulation timeout.");
        $fatal;
    end

endmodule