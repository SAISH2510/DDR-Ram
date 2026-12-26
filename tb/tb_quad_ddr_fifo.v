`timescale 1ns/1ps

module tb_quad_ddr_fifo;

    parameter DATA_WIDTH = 64;
    parameter ADDR_WIDTH = 14;
  	
  	integer read_count0 = 0;
    integer read_count1 = 0;
    integer read_count2 = 0;
    integer read_count3 = 0;

    reg clk;
    reg rst;

    // ============================================
    // CHANNEL 0
    // ============================================

    reg ch0_write_en, ch0_read_en, ch0_read_ready;
    reg [ADDR_WIDTH-1:0] ch0_address;
    reg [DATA_WIDTH-1:0] ch0_write_data;

    wire ch0_ready;
    wire [DATA_WIDTH-1:0] ch0_read_data;
    wire ch0_read_valid;
    wire ch0_write_done;

    // ============================================
    // CHANNEL 1
    // ============================================

    reg ch1_write_en, ch1_read_en, ch1_read_ready;
    reg [ADDR_WIDTH-1:0] ch1_address;
    reg [DATA_WIDTH-1:0] ch1_write_data;

    wire ch1_ready;
    wire [DATA_WIDTH-1:0] ch1_read_data;
    wire ch1_read_valid;
    wire ch1_write_done;

    // ============================================
    // CHANNEL 2
    // ============================================

    reg ch2_write_en, ch2_read_en, ch2_read_ready;
    reg [ADDR_WIDTH-1:0] ch2_address;
    reg [DATA_WIDTH-1:0] ch2_write_data;

    wire ch2_ready;
    wire [DATA_WIDTH-1:0] ch2_read_data;
    wire ch2_read_valid;
    wire ch2_write_done;

    // ============================================
    // CHANNEL 3
    // ============================================

    reg ch3_write_en, ch3_read_en, ch3_read_ready;
    reg [ADDR_WIDTH-1:0] ch3_address;
    reg [DATA_WIDTH-1:0] ch3_write_data;

    wire ch3_ready;
    wire [DATA_WIDTH-1:0] ch3_read_data;
    wire ch3_read_valid;
    wire ch3_write_done;


    integer write_count0 = 0;
    integer write_count1 = 0;
    integer write_count2 = 0;
    integer write_count3 = 0;

    integer errors = 0;


    // ============================================
    // DUT
    // ============================================

    quad_ddr_top dut (

        .clk(clk),
        .rst(rst),

        .ch0_write_en(ch0_write_en),
        .ch0_read_en(ch0_read_en),
        .ch0_read_ready(ch0_read_ready),
        .ch0_address(ch0_address),
        .ch0_write_data(ch0_write_data),
        .ch0_ready(ch0_ready),
        .ch0_read_data(ch0_read_data),
        .ch0_read_valid(ch0_read_valid),
        .ch0_write_done(ch0_write_done),

        .ch1_write_en(ch1_write_en),
        .ch1_read_en(ch1_read_en),
        .ch1_read_ready(ch1_read_ready),
        .ch1_address(ch1_address),
        .ch1_write_data(ch1_write_data),
        .ch1_ready(ch1_ready),
        .ch1_read_data(ch1_read_data),
        .ch1_read_valid(ch1_read_valid),
        .ch1_write_done(ch1_write_done),

        .ch2_write_en(ch2_write_en),
        .ch2_read_en(ch2_read_en),
        .ch2_read_ready(ch2_read_ready),
        .ch2_address(ch2_address),
        .ch2_write_data(ch2_write_data),
        .ch2_ready(ch2_ready),
        .ch2_read_data(ch2_read_data),
        .ch2_read_valid(ch2_read_valid),
        .ch2_write_done(ch2_write_done),

        .ch3_write_en(ch3_write_en),
        .ch3_read_en(ch3_read_en),
        .ch3_read_ready(ch3_read_ready),
        .ch3_address(ch3_address),
        .ch3_write_data(ch3_write_data),
        .ch3_ready(ch3_ready),
        .ch3_read_data(ch3_read_data),
        .ch3_read_valid(ch3_read_valid),
        .ch3_write_done(ch3_write_done)

    );


    // ============================================
    // CLOCK
    // ============================================

    always #5 clk = ~clk;


    // ============================================
    // VCD GENERATION
    // ============================================

    initial begin

        $dumpfile("quad_ddr_fifo.vcd");
        $dumpvars(0, tb_quad_ddr_fifo);

    end


    // ============================================
    // WRITE COMPLETION COUNTERS
    // ============================================

    always @(posedge clk) begin

        if (rst) begin
            write_count0 <= 0;
            write_count1 <= 0;
            write_count2 <= 0;
            write_count3 <= 0;
        end

        else begin

            if (ch0_write_done)
                write_count0 <= write_count0 + 1;

            if (ch1_write_done)
                write_count1 <= write_count1 + 1;

            if (ch2_write_done)
                write_count2 <= write_count2 + 1;

            if (ch3_write_done)
                write_count3 <= write_count3 + 1;

        end

    end


    // ============================================
    // WRITE TASKS
    // ============================================

    task write_ch0(
        input [13:0] addr,
        input [63:0] data
    );
    begin

        @(negedge clk);

        ch0_address = addr;
        ch0_write_data = data;
        ch0_write_en = 1;

        do @(posedge clk);
        while (!ch0_ready);

        @(negedge clk);
        ch0_write_en = 0;

    end
    endtask


    task write_ch1(
        input [13:0] addr,
        input [63:0] data
    );
    begin

        @(negedge clk);

        ch1_address = addr;
        ch1_write_data = data;
        ch1_write_en = 1;

        do @(posedge clk);
        while (!ch1_ready);

        @(negedge clk);
        ch1_write_en = 0;

    end
    endtask


    task write_ch2(
        input [13:0] addr,
        input [63:0] data
    );
    begin

        @(negedge clk);

        ch2_address = addr;
        ch2_write_data = data;
        ch2_write_en = 1;

        do @(posedge clk);
        while (!ch2_ready);

        @(negedge clk);
        ch2_write_en = 0;

    end
    endtask


    task write_ch3(
        input [13:0] addr,
        input [63:0] data
    );
    begin

        @(negedge clk);

        ch3_address = addr;
        ch3_write_data = data;
        ch3_write_en = 1;

        do @(posedge clk);
        while (!ch3_ready);

        @(negedge clk);
        ch3_write_en = 0;

    end
    endtask


    // ============================================
    // READ REQUEST TASKS
    // ============================================

    task read_request_ch0(input [13:0] addr);
    begin

        @(negedge clk);

        ch0_address = addr;
        ch0_read_en = 1;

        do @(posedge clk);
        while (!ch0_ready);

        @(negedge clk);
        ch0_read_en = 0;

        wait(ch0_ready);

    end
    endtask


    task read_request_ch1(input [13:0] addr);
    begin

        @(negedge clk);

        ch1_address = addr;
        ch1_read_en = 1;

        do @(posedge clk);
        while (!ch1_ready);

        @(negedge clk);
        ch1_read_en = 0;

        wait(ch1_ready);

    end
    endtask


    task read_request_ch2(input [13:0] addr);
    begin

        @(negedge clk);

        ch2_address = addr;
        ch2_read_en = 1;

        do @(posedge clk);
        while (!ch2_ready);

        @(negedge clk);
        ch2_read_en = 0;

        wait(ch2_ready);

    end
    endtask


    task read_request_ch3(input [13:0] addr);
    begin

        @(negedge clk);

        ch3_address = addr;
        ch3_read_en = 1;

        do @(posedge clk);
        while (!ch3_ready);

        @(negedge clk);
        ch3_read_en = 0;

        wait(ch3_ready);

    end
    endtask


    // ============================================
    // READ FIFO DATA CHECK TASKS
    // ============================================

    task check_ch0(input [63:0] expected);
    begin

        if (!ch0_read_valid) begin

            $display("ERROR: CH0 read FIFO empty");
            errors = errors + 1;

        end

        else begin

            ch0_read_ready = 1;

            @(posedge clk);
            #1;

            if (ch0_read_data !== expected) begin

                $display(
                    "ERROR CH0: Expected %h, Got %h",
                    expected, ch0_read_data
                );

                errors = errors + 1;

            end

            else begin

                $display("PASS CH0: %h", ch0_read_data);

            end

            @(negedge clk);
            ch0_read_ready = 0;

        end

    end
    endtask


    task check_ch1(input [63:0] expected);
    begin

        if (!ch1_read_valid) begin

            $display("ERROR: CH1 read FIFO empty");
            errors = errors + 1;

        end

        else begin

            ch1_read_ready = 1;

            @(posedge clk);
            #1;

            if (ch1_read_data !== expected) begin

                $display(
                    "ERROR CH1: Expected %h, Got %h",
                    expected, ch1_read_data
                );

                errors = errors + 1;

            end

            else begin

                $display("PASS CH1: %h", ch1_read_data);

            end

            @(negedge clk);
            ch1_read_ready = 0;

        end

    end
    endtask


    task check_ch2(input [63:0] expected);
    begin

        if (!ch2_read_valid) begin

            $display("ERROR: CH2 read FIFO empty");
            errors = errors + 1;

        end

        else begin

            ch2_read_ready = 1;

            @(posedge clk);
            #1;

            if (ch2_read_data !== expected) begin

                $display(
                    "ERROR CH2: Expected %h, Got %h",
                    expected, ch2_read_data
                );

                errors = errors + 1;

            end

            else begin

                $display("PASS CH2: %h", ch2_read_data);

            end

            @(negedge clk);
            ch2_read_ready = 0;

        end

    end
    endtask


    task check_ch3(input [63:0] expected);
    begin

        if (!ch3_read_valid) begin

            $display("ERROR: CH3 read FIFO empty");
            errors = errors + 1;

        end

        else begin

            ch3_read_ready = 1;

            @(posedge clk);
            #1;

            if (ch3_read_data !== expected) begin

                $display(
                    "ERROR CH3: Expected %h, Got %h",
                    expected, ch3_read_data
                );

                errors = errors + 1;

            end

            else begin

                $display("PASS CH3: %h", ch3_read_data);

            end

            @(negedge clk);
            ch3_read_ready = 0;

        end

    end
    endtask
  	
  	always @(posedge clk) begin

    if (rst) begin
        read_count0 <= 0;
        read_count1 <= 0;
        read_count2 <= 0;
        read_count3 <= 0;
    end

    else begin

        if (dut.interface_read_valid[0])
            read_count0 <= read_count0 + 1;

        if (dut.interface_read_valid[1])
            read_count1 <= read_count1 + 1;

        if (dut.interface_read_valid[2])
            read_count2 <= read_count2 + 1;

        if (dut.interface_read_valid[3])
            read_count3 <= read_count3 + 1;

    end

end


    // ============================================
    // FIFO OCCUPANCY MONITOR
    // ============================================

    initial begin

    $monitor(
        "TIME=%0t | READ RESPONSES: CH0=%0d CH1=%0d CH2=%0d CH3=%0d",
        $time,
        read_count0,
        read_count1,
        read_count2,
        read_count3
    );

	end


    // ============================================
    // MAIN TEST
    // ============================================

    initial begin

        clk = 0;
        rst = 1;

        ch0_write_en = 0;
        ch0_read_en = 0;
        ch0_read_ready = 0;

        ch1_write_en = 0;
        ch1_read_en = 0;
        ch1_read_ready = 0;

        ch2_write_en = 0;
        ch2_read_en = 0;
        ch2_read_ready = 0;

        ch3_write_en = 0;
        ch3_read_en = 0;
        ch3_read_ready = 0;

        ch0_address = 0;
        ch0_write_data = 0;

        ch1_address = 0;
        ch1_write_data = 0;

        ch2_address = 0;
        ch2_write_data = 0;

        ch3_address = 0;
        ch3_write_data = 0;


        // RESET

        repeat (5) @(posedge clk);

        @(negedge clk);
        rst = 0;


        // ========================================
        // TEST 1: PARALLEL FIFO WRITES
        // ========================================

        $display("\n========================================");
        $display("TEST 1: PARALLEL FIFO WRITES");
        $display("========================================");

        fork

            begin

                write_ch0(14'h001, 64'hA000_0000_0000_0001);
                write_ch0(14'h002, 64'hA000_0000_0000_0002);
                write_ch0(14'h003, 64'hA000_0000_0000_0003);

            end

            begin

                write_ch1(14'h011, 64'hB000_0000_0000_0001);
                write_ch1(14'h012, 64'hB000_0000_0000_0002);
                write_ch1(14'h013, 64'hB000_0000_0000_0003);

            end

            begin

                write_ch2(14'h021, 64'hC000_0000_0000_0001);
                write_ch2(14'h022, 64'hC000_0000_0000_0002);
                write_ch2(14'h023, 64'hC000_0000_0000_0003);

            end

            begin

                write_ch3(14'h031, 64'hD000_0000_0000_0001);
                write_ch3(14'h032, 64'hD000_0000_0000_0002);
                write_ch3(14'h033, 64'hD000_0000_0000_0003);

            end

        join


        wait(
            write_count0 == 3 &&
            write_count1 == 3 &&
            write_count2 == 3 &&
            write_count3 == 3
        );

        $display("PASS: All 12 writes completed.");


        // ========================================
        // TEST 2: READ FIFO BUFFERING
        // ========================================

        $display("\n========================================");
        $display("TEST 2: READ FIFO BUFFERING");
        $display("========================================");

        fork

            begin
                read_request_ch0(14'h001);
                read_request_ch0(14'h002);
                read_request_ch0(14'h003);
            end

            begin
                read_request_ch1(14'h011);
                read_request_ch1(14'h012);
                read_request_ch1(14'h013);
            end

            begin
                read_request_ch2(14'h021);
                read_request_ch2(14'h022);
                read_request_ch2(14'h023);
            end

            begin
                read_request_ch3(14'h031);
                read_request_ch3(14'h032);
                read_request_ch3(14'h033);
            end

        join


        // Wait for exactly three responses in every FIFO.

        
      $display("\nWaiting for all four channels to return three 					responses...");

		wait(
    	read_count0 == 3 &&
   	 	read_count1 == 3 &&
    	read_count2 == 3 &&
    	read_count3 == 3
		);

$display("PASS: All 12 read responses received.");



        // ========================================
        // TEST 3: READ FIFO DATA VERIFICATION
        // ========================================

        $display("\n========================================");
        $display("TEST 3: READ FIFO DATA CHECK");
        $display("========================================");


        // Channel 0

        check_ch0(64'hA000_0000_0000_0001);
        check_ch0(64'hA000_0000_0000_0002);
        check_ch0(64'hA000_0000_0000_0003);


        // Channel 1

        check_ch1(64'hB000_0000_0000_0001);
        check_ch1(64'hB000_0000_0000_0002);
        check_ch1(64'hB000_0000_0000_0003);


        // Channel 2

        check_ch2(64'hC000_0000_0000_0001);
        check_ch2(64'hC000_0000_0000_0002);
        check_ch2(64'hC000_0000_0000_0003);


        // Channel 3

        check_ch3(64'hD000_0000_0000_0001);
        check_ch3(64'hD000_0000_0000_0002);
        check_ch3(64'hD000_0000_0000_0003);


        // ========================================
        // FINAL RESULT
        // ========================================

        $display("\n========================================");

        if (errors == 0)

            $display("ALL FIFO TESTS PASSED");

        else

            $display("FIFO TEST FAILED: %0d ERRORS", errors);

        $display("========================================");

        $finish;

    end


    // ============================================
    // SIMULATION TIMEOUT
    // ============================================

    initial begin

        #200000;

        $display("ERROR: SIMULATION TIMEOUT");

        $finish;

    end

endmodule
