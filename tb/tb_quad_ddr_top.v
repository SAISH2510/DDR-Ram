`timescale 1ns/1ps

module tb_quad_ddr_top;

    parameter ADDR_WIDTH = 16;
    parameter DATA_WIDTH = 64;

    reg clk;
    reg rst;

    reg request_valid;
    reg write_enable;

    reg [ADDR_WIDTH-1:0] address;
    reg [DATA_WIDTH-1:0] write_data;

    wire request_ready;
    wire [DATA_WIDTH-1:0] read_data;
    wire read_valid;
    wire write_done;

    integer ch;
    integer bank;
    integer row;
    integer col;
    integer test_count;

    reg [ADDR_WIDTH-1:0] test_address;
    reg [DATA_WIDTH-1:0] expected_data;

    // DUT
    quad_ddr_top DUT (
        .clk(clk),
        .rst(rst),

        .request_valid(request_valid),
        .write_enable(write_enable),

        .address(address),
        .write_data(write_data),

        .request_ready(request_ready),

        .read_data(read_data),
        .read_valid(read_valid),
        .write_done(write_done)
    );

    // Clock: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Waveform generation
    initial begin
        $dumpfile("verification/waveforms/quad_ddr_wave.vcd");
        $dumpvars(0, tb_quad_ddr_top);
    end

    // Address format:
    // [15:14] unused
    // [13:8]  row
    // [7:2]   column
    // [1:0]   bank
    // Channel is selected by the global address [1:0].
    //
    // The local address is global_address[15:2].
    // Therefore, local address [1:0] selects the bank.

    function [15:0] make_address;
        input [1:0] channel;
        input [1:0] bank_num;
        input [5:0] row_num;
        input [5:0] col_num;

        begin
            make_address = {
                2'b00,
                row_num,
                col_num,
                bank_num,
                channel
            };
        end
    endfunction

    // Generate a unique data pattern
    function [63:0] make_data;
        input [1:0] channel;
        input [1:0] bank_num;
        input [5:0] row_num;
        input [5:0] col_num;

        begin
            make_data =
                64'hA500000000000000 |
                (channel << 24) |
                (bank_num << 20) |
                (row_num << 10) |
                col_num;
        end
    endfunction

    // WRITE TASK
    task write_request;
        input [15:0] addr;
        input [63:0] data;

        integer timeout_count;

        begin
            // Wait until the host can accept a request
            timeout_count = 0;

            while (request_ready !== 1'b1 && timeout_count < 1000) begin
                @(negedge clk);
                timeout_count = timeout_count + 1;
            end

            if (request_ready !== 1'b1) begin
                $display("ERROR: Write request timeout waiting for ready.");
                $fatal;
            end

            @(negedge clk);

            address       = addr;
            write_data    = data;
            write_enable  = 1'b1;
            request_valid = 1'b1;

            @(negedge clk);

            request_valid = 1'b0;

            // Wait for write completion
            timeout_count = 0;

            while (write_done !== 1'b1 && timeout_count < 1000) begin
                @(negedge clk);
                timeout_count = timeout_count + 1;
            end

            if (write_done !== 1'b1) begin
                $display("ERROR: Write completion timeout.");
                $fatal;
            end

            test_count = test_count + 1;

            $display(
                "WRITE PASS | Address=%h | Data=%h",
                addr, data
            );

            @(negedge clk);
        end
    endtask

    // READ TASK
    task read_request;
        input [15:0] addr;
        input [63:0] expected;

        integer timeout_count;

        begin
            timeout_count = 0;

            while (request_ready !== 1'b1 && timeout_count < 1000) begin
                @(negedge clk);
                timeout_count = timeout_count + 1;
            end

            if (request_ready !== 1'b1) begin
                $display("ERROR: Read request timeout waiting for ready.");
                $fatal;
            end

            @(negedge clk);

            address       = addr;
            write_enable  = 1'b0;
            request_valid = 1'b1;

            @(negedge clk);

            request_valid = 1'b0;

            // Wait for read response
            timeout_count = 0;

            while (read_valid !== 1'b1 && timeout_count < 1000) begin
                @(negedge clk);
                timeout_count = timeout_count + 1;
            end

            if (read_valid !== 1'b1) begin
                $display("ERROR: Read response timeout.");
                $fatal;
            end

            if (read_data !== expected) begin
                $display("READ FAIL");
                $display("Address  : %h", addr);
                $display("Expected : %h", expected);
                $display("Received : %h", read_data);
                $fatal;
            end

            test_count = test_count + 1;

            $display(
                "READ PASS  | Address=%h | Data=%h",
                addr, read_data
            );

            @(negedge clk);
        end
    endtask

    // MAIN TEST SEQUENCE
    initial begin

        rst = 1'b1;

        request_valid = 1'b0;
        write_enable  = 1'b0;

        address    = 0;
        write_data = 0;

        test_count = 0;

        // RESET
        repeat (5) @(negedge clk);

        rst = 1'b0;

        repeat (3) @(negedge clk);

        $display("\n======================================");
        $display(" QUAD CHANNEL DDR RAM VERIFICATION");
        $display("======================================\n");

        // TEST 1:
        // Write to every channel and every bank.
        // Also vary rows and columns.

        $display("\nTEST 1: FOUR CHANNELS AND FOUR BANKS");

        for (ch = 0; ch < 4; ch = ch + 1) begin

            for (bank = 0; bank < 4; bank = bank + 1) begin

                for (row = 0; row < 3; row = row + 1) begin

                    for (col = 0; col < 4; col = col + 1) begin

                        test_address = make_address(
                            ch[1:0],
                            bank[1:0],
                            row[5:0],
                            col[5:0]
                        );

                        expected_data = make_data(
                            ch[1:0],
                            bank[1:0],
                            row[5:0],
                            col[5:0]
                        );

                        write_request(
                            test_address,
                            expected_data
                        );

                    end
                end
            end
        end

        // TEST 2:
        // Read back every previously written location.

        $display("\nTEST 2: READ BACK ALL STORED DATA");

        for (ch = 0; ch < 4; ch = ch + 1) begin

            for (bank = 0; bank < 4; bank = bank + 1) begin

                for (row = 0; row < 3; row = row + 1) begin

                    for (col = 0; col < 4; col = col + 1) begin

                        test_address = make_address(
                            ch[1:0],
                            bank[1:0],
                            row[5:0],
                            col[5:0]
                        );

                        expected_data = make_data(
                            ch[1:0],
                            bank[1:0],
                            row[5:0],
                            col[5:0]
                        );

                        read_request(
                            test_address,
                            expected_data
                        );

                    end
                end
            end
        end

        // TEST 3:
        // Overwrite an existing address.

        $display("\nTEST 3: OVERWRITE TEST");

        test_address = make_address(2'd0, 2'd0, 6'd0, 6'd0);

        write_request(
            test_address,
            64'h123456789ABCDEF0
        );

        read_request(
            test_address,
            64'h123456789ABCDEF0
        );

        // TEST 4:
        // Channel isolation.
        // Same local address, different channels.

        $display("\nTEST 4: CHANNEL ISOLATION");

        for (ch = 0; ch < 4; ch = ch + 1) begin

            test_address = make_address(
                ch[1:0], 2'd1, 6'd5, 6'd7
            );

            expected_data = 64'hF000000000000000 | ch;

            write_request(test_address, expected_data);

        end

        for (ch = 0; ch < 4; ch = ch + 1) begin

            test_address = make_address(
                ch[1:0], 2'd1, 6'd5, 6'd7
            );

            expected_data = 64'hF000000000000000 | ch;

            read_request(test_address, expected_data);

        end

        $display("\n======================================");
        $display(" ALL QUAD CHANNEL TESTS PASSED");
        $display(" Total successful operations: %0d", test_count);
        $display("======================================");

        #20;
        $finish;

    end

    // Global timeout
    initial begin
        #1000000;
        $display("ERROR: Global simulation timeout.");
        $fatal;
    end

endmodule