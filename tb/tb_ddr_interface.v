`timescale 1ns/1ps

module tb_ddr_interface;

    parameter DATA_WIDTH = 32;

    reg clk;
    reg rst;

    // Write inputs
    reg [DATA_WIDTH-1:0] write_rise;
    reg [DATA_WIDTH-1:0] write_fall;
    reg write_valid;
    wire write_ready;

    // Read inputs
    reg [DATA_WIDTH-1:0] read_rise;
    reg [DATA_WIDTH-1:0] read_fall;
    reg read_valid;

    // DDR write outputs
    wire [DATA_WIDTH-1:0] ddr_write_rise;
    wire [DATA_WIDTH-1:0] ddr_write_fall;

    wire [2*DATA_WIDTH-1:0] ddr_write_data;
    wire ddr_write_valid;

    reg ddr_write_ready;

    // DDR read outputs
    wire [2*DATA_WIDTH-1:0] ddr_read_data;
    wire ddr_read_valid;

    reg ddr_read_ready;


    // =====================================
    // DUT
    // =====================================

    ddr_interface #(
        .DATA_WIDTH(DATA_WIDTH)
    ) DUT (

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


    // =====================================
    // CLOCK GENERATION
    // =====================================

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // =====================================
    // WAVEFORM GENERATION
    // =====================================

    initial begin
        $dumpfile("ddr_interface.vcd");
        $dumpvars(0, tb_ddr_interface);
    end


    // =====================================
    // TEST SEQUENCE
    // =====================================

    initial begin

        rst = 1;

        write_rise = 0;
        write_fall = 0;
        write_valid = 0;
        ddr_write_ready = 0;

        read_rise = 0;
        read_fall = 0;
        read_valid = 0;
        ddr_read_ready = 0;

        repeat (3) @(posedge clk);
        #1;
        rst = 0;

        $display("----------------------------------");
        $display("DDR INTERFACE VERIFICATION STARTED");
        $display("----------------------------------");


        // =================================
        // TEST 1: WRITE RISING + FALLING
        // =================================

        $display("\nTEST 1: DDR WRITE CAPTURE");

        @(negedge clk);

        write_rise = 32'h00000011;
        write_fall = 32'h00000012;
        write_valid = 1;

        @(posedge clk);
        #1;
        write_valid = 0;

        // Wait for complete DDR word
        wait_write_valid();

        if (ddr_write_data !== 64'h00000012_00000011)
            $fatal(1, "TEST 1 FAILED: Incorrect DDR write data");

        $display("Rising data  : %h", ddr_write_rise);
        $display("Falling data : %h", ddr_write_fall);
        $display("Combined data: %h", ddr_write_data);
        $display("TEST 1 PASSED");


        // =================================
        // TEST 2: WRITE VALID HOLD
        // =================================

        $display("\nTEST 2: WRITE VALID HANDSHAKE");

        repeat (2) begin
            @(posedge clk);
            #1;

            if (!ddr_write_valid)
                $fatal(1, "TEST 2 FAILED: Write valid did not hold");

            if (ddr_write_data !== 64'h00000012_00000011)
                $fatal(1, "TEST 2 FAILED: Write data changed");
        end

        @(negedge clk);
        ddr_write_ready = 1;

        @(posedge clk);
        #1;

        if (ddr_write_valid)
            $fatal(1, "TEST 2 FAILED: Write valid did not clear");

        @(negedge clk);
        ddr_write_ready = 0;

        $display("TEST 2 PASSED");


        // =================================
        // TEST 3: SECOND DDR WRITE
        // =================================

        $display("\nTEST 3: SECOND DDR WRITE");

        @(negedge clk);

        write_rise = 32'h00000051;
        write_fall = 32'h00000052;
        write_valid = 1;

        @(posedge clk);
        #1;
        write_valid = 0;

        wait_write_valid();

        if (ddr_write_data !== 64'h00000052_00000051)
            $fatal(1, "TEST 3 FAILED: Incorrect second write");

        $display("Combined data: %h", ddr_write_data);
        $display("TEST 3 PASSED");

        @(negedge clk);
        ddr_write_ready = 1;

        @(posedge clk);
        #1;

        @(negedge clk);
        ddr_write_ready = 0;


        // =================================
        // TEST 4: DDR READ CAPTURE
        // =================================

        $display("\nTEST 4: DDR READ CAPTURE");

        @(negedge clk);

        read_rise = 32'h00000021;
        read_fall = 32'h00000022;
        read_valid = 1;

        @(posedge clk);
        #1;
        read_valid = 0;

        wait_read_valid();

        if (ddr_read_data !== 64'h00000022_00000021)
            $fatal(1, "TEST 4 FAILED: Incorrect DDR read data");

        $display("Combined read data: %h", ddr_read_data);
        $display("TEST 4 PASSED");


        // =================================
        // TEST 5: READ VALID HOLD
        // =================================

        $display("\nTEST 5: READ VALID HANDSHAKE");

        repeat (2) begin
            @(posedge clk);
            #1;

            if (!ddr_read_valid)
                $fatal(1, "TEST 5 FAILED: Read valid did not hold");

            if (ddr_read_data !== 64'h00000022_00000021)
                $fatal(1, "TEST 5 FAILED: Read data changed");
        end

        @(negedge clk);
        ddr_read_ready = 1;

        @(posedge clk);
        #1;

        if (ddr_read_valid)
            $fatal(1, "TEST 5 FAILED: Read valid did not clear");

        @(negedge clk);
        ddr_read_ready = 0;

        $display("TEST 5 PASSED");


        // =================================
        // TEST 6: SECOND DDR READ
        // =================================

        $display("\nTEST 6: SECOND DDR READ");

        @(negedge clk);

        read_rise = 32'h0000007F;
        read_fall = 32'h00000080;
        read_valid = 1;

        @(posedge clk);
        #1;
        read_valid = 0;

        wait_read_valid();

        if (ddr_read_data !== 64'h00000080_0000007F)
            $fatal(1, "TEST 6 FAILED: Incorrect second read");

        $display("Combined read data: %h", ddr_read_data);
        $display("TEST 6 PASSED");

        @(negedge clk);
        ddr_read_ready = 1;

        @(posedge clk);
        #1;

        @(negedge clk);
        ddr_read_ready = 0;


        // =================================
        // FINISH
        // =================================

        $display("\n----------------------------------");
        $display("ALL DDR TESTS COMPLETED");
        $display("----------------------------------");

        #20;
        $finish;

    end


    // =====================================
    // WAIT FOR WRITE VALID WITH TIMEOUT
    // =====================================

    task wait_write_valid;
        integer count;
        begin
            count = 0;

            while (!ddr_write_valid && count < 10) begin
                @(negedge clk);
                count = count + 1;
            end

            if (!ddr_write_valid)
                $fatal(1, "TIMEOUT: DDR write valid not received");
        end
    endtask


    // =====================================
    // WAIT FOR READ VALID WITH TIMEOUT
    // =====================================

    task wait_read_valid;
        integer count;
        begin
            count = 0;

            while (!ddr_read_valid && count < 10) begin
                @(negedge clk);
                count = count + 1;
            end

            if (!ddr_read_valid)
                $fatal(1, "TIMEOUT: DDR read valid not received");
        end
    endtask

endmodule