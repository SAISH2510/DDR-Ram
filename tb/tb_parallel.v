`timescale 1ns/1ps

module tb_quad_channel_parallel;

reg clk;
reg rst;

// ========================================
// CHANNEL INPUTS
// ========================================

reg ch0_write_en, ch0_read_en;
reg ch1_write_en, ch1_read_en;
reg ch2_write_en, ch2_read_en;
reg ch3_write_en, ch3_read_en;

reg [13:0] ch0_address;
reg [13:0] ch1_address;
reg [13:0] ch2_address;
reg [13:0] ch3_address;

reg [63:0] ch0_write_data;
reg [63:0] ch1_write_data;
reg [63:0] ch2_write_data;
reg [63:0] ch3_write_data;


// ========================================
// CHANNEL OUTPUTS
// ========================================

wire ch0_ready, ch1_ready;
wire ch2_ready, ch3_ready;

wire [63:0] ch0_read_data;
wire [63:0] ch1_read_data;
wire [63:0] ch2_read_data;
wire [63:0] ch3_read_data;

wire ch0_read_valid, ch1_read_valid;
wire ch2_read_valid, ch3_read_valid;

wire ch0_write_done, ch1_write_done;
wire ch2_write_done, ch3_write_done;


// ========================================
// STATUS TRACKING
// ========================================

reg [3:0] write_seen;
reg [3:0] read_seen;

reg [63:0] captured_data [0:3];

integer timeout;


// ========================================
// SINGLE DUT
// ========================================

quad_ddr_top DUT (

    .clk(clk),
    .rst(rst),

    // CHANNEL 0
    .ch0_write_en(ch0_write_en),
    .ch0_read_en(ch0_read_en),
    .ch0_address(ch0_address),
    .ch0_write_data(ch0_write_data),

    .ch0_ready(ch0_ready),
    .ch0_read_data(ch0_read_data),
    .ch0_read_valid(ch0_read_valid),
    .ch0_write_done(ch0_write_done),

    // CHANNEL 1
    .ch1_write_en(ch1_write_en),
    .ch1_read_en(ch1_read_en),
    .ch1_address(ch1_address),
    .ch1_write_data(ch1_write_data),

    .ch1_ready(ch1_ready),
    .ch1_read_data(ch1_read_data),
    .ch1_read_valid(ch1_read_valid),
    .ch1_write_done(ch1_write_done),

    // CHANNEL 2
    .ch2_write_en(ch2_write_en),
    .ch2_read_en(ch2_read_en),
    .ch2_address(ch2_address),
    .ch2_write_data(ch2_write_data),

    .ch2_ready(ch2_ready),
    .ch2_read_data(ch2_read_data),
    .ch2_read_valid(ch2_read_valid),
    .ch2_write_done(ch2_write_done),

    // CHANNEL 3
    .ch3_write_en(ch3_write_en),
    .ch3_read_en(ch3_read_en),
    .ch3_address(ch3_address),
    .ch3_write_data(ch3_write_data),

    .ch3_ready(ch3_ready),
    .ch3_read_data(ch3_read_data),
    .ch3_read_valid(ch3_read_valid),
    .ch3_write_done(ch3_write_done)

);


// ========================================
// CLOCK
// ========================================

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end


// ========================================
// WAVEFORM
// ========================================

initial begin
    $dumpfile("quad_channel_parallel.vcd");
    $dumpvars(0, tb_quad_channel_parallel);
end


// ========================================
// CAPTURE COMPLETION SIGNALS
// ========================================

always @(posedge clk) begin

    if (rst) begin
        write_seen <= 0;
        read_seen <= 0;
    end

    else begin

        if (ch0_write_done)
            write_seen[0] <= 1;

        if (ch1_write_done)
            write_seen[1] <= 1;

        if (ch2_write_done)
            write_seen[2] <= 1;

        if (ch3_write_done)
            write_seen[3] <= 1;


        if (ch0_read_valid) begin
            read_seen[0] <= 1;
            captured_data[0] <= ch0_read_data;
        end

        if (ch1_read_valid) begin
            read_seen[1] <= 1;
            captured_data[1] <= ch1_read_data;
        end

        if (ch2_read_valid) begin
            read_seen[2] <= 1;
            captured_data[2] <= ch2_read_data;
        end

        if (ch3_read_valid) begin
            read_seen[3] <= 1;
            captured_data[3] <= ch3_read_data;
        end

    end

end


// ========================================
// MAIN TEST
// ========================================

initial begin

    rst = 1;

    ch0_write_en = 0;
    ch1_write_en = 0;
    ch2_write_en = 0;
    ch3_write_en = 0;

    ch0_read_en = 0;
    ch1_read_en = 0;
    ch2_read_en = 0;
    ch3_read_en = 0;

    ch0_address = 0;
    ch1_address = 0;
    ch2_address = 0;
    ch3_address = 0;

    ch0_write_data = 0;
    ch1_write_data = 0;
    ch2_write_data = 0;
    ch3_write_data = 0;

    repeat(3) @(negedge clk);

    rst = 0;

    // Wait until all four channels are ready

    wait(ch0_ready && ch1_ready &&
         ch2_ready && ch3_ready);

    // ====================================
    // ROUND 1: SIMULTANEOUS WRITE
    // ====================================

    @(negedge clk);

    ch0_address = 14'h0001;
    ch1_address = 14'h0002;
    ch2_address = 14'h0003;
    ch3_address = 14'h0004;

    ch0_write_data = 64'h00000012_00000011;
    ch1_write_data = 64'h00000022_00000021;
    ch2_write_data = 64'h00000032_00000031;
    ch3_write_data = 64'h00000042_00000041;

    // Assert all four write enables together

    ch0_write_en = 1;
    ch1_write_en = 1;
    ch2_write_en = 1;
    ch3_write_en = 1;

    @(posedge clk);
    #1;

    ch0_write_en = 0;
    ch1_write_en = 0;
    ch2_write_en = 0;
    ch3_write_en = 0;

    timeout = 0;

    while (write_seen != 4'b1111 && timeout < 200) begin
        @(posedge clk);
        #1;
        timeout = timeout + 1;
    end

    if (write_seen != 4'b1111)
        $fatal(1, "ROUND 1 WRITE TIMEOUT");

    $display("ROUND 1: ALL FOUR WRITES COMPLETED");


    // ====================================
    // ROUND 1: SIMULTANEOUS READ
    // ====================================

    @(negedge clk);

    read_seen = 0;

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

    timeout = 0;

    while (read_seen != 4'b1111 && timeout < 200) begin
        @(posedge clk);
        #1;
        timeout = timeout + 1;
    end

    if (read_seen != 4'b1111)
        $fatal(1, "ROUND 1 READ TIMEOUT");


    if (captured_data[0] !== 64'h00000012_00000011)
        $fatal(1, "CH0 ROUND 1 DATA ERROR");

    if (captured_data[1] !== 64'h00000022_00000021)
        $fatal(1, "CH1 ROUND 1 DATA ERROR");

    if (captured_data[2] !== 64'h00000032_00000031)
        $fatal(1, "CH2 ROUND 1 DATA ERROR");

    if (captured_data[3] !== 64'h00000042_00000041)
        $fatal(1, "CH3 ROUND 1 DATA ERROR");

    $display("ROUND 1: ALL FOUR READS VERIFIED");


    // ====================================
    // ROUND 2: SIMULTANEOUS WRITE
    // ====================================

    @(negedge clk);

    write_seen = 0;

    ch0_write_data = 64'h00000052_00000051;
    ch1_write_data = 64'h00000062_00000061;
    ch2_write_data = 64'h00000072_00000071;
    ch3_write_data = 64'h00000080_0000007F;

    ch0_write_en = 1;
    ch1_write_en = 1;
    ch2_write_en = 1;
    ch3_write_en = 1;

    @(posedge clk);
    #1;

    ch0_write_en = 0;
    ch1_write_en = 0;
    ch2_write_en = 0;
    ch3_write_en = 0;

    timeout = 0;

    while (write_seen != 4'b1111 && timeout < 200) begin
        @(posedge clk);
        #1;
        timeout = timeout + 1;
    end

    if (write_seen != 4'b1111)
        $fatal(1, "ROUND 2 WRITE TIMEOUT");

    $display("ROUND 2: ALL FOUR WRITES COMPLETED");


    // ====================================
    // ROUND 2: SIMULTANEOUS READ
    // ====================================

    @(negedge clk);

    read_seen = 0;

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

    timeout = 0;

    while (read_seen != 4'b1111 && timeout < 200) begin
        @(posedge clk);
        #1;
        timeout = timeout + 1;
    end

    if (read_seen != 4'b1111)
        $fatal(1, "ROUND 2 READ TIMEOUT");


    if (captured_data[0] !== 64'h00000052_00000051)
        $fatal(1, "CH0 ROUND 2 DATA ERROR");

    if (captured_data[1] !== 64'h00000062_00000061)
        $fatal(1, "CH1 ROUND 2 DATA ERROR");

    if (captured_data[2] !== 64'h00000072_00000071)
        $fatal(1, "CH2 ROUND 2 DATA ERROR");

    if (captured_data[3] !== 64'h00000080_0000007F)
        $fatal(1, "CH3 ROUND 2 DATA ERROR");


    // ====================================
    // FINAL RESULTS
    // ====================================

    $display("-----------------------------------");
    $display("QUAD CHANNEL PARALLEL TEST PASSED");
    $display("-----------------------------------");

    $display("CH0 DATA: %h", captured_data[0]);
    $display("CH1 DATA: %h", captured_data[1]);
    $display("CH2 DATA: %h", captured_data[2]);
    $display("CH3 DATA: %h", captured_data[3]);

    $display("-----------------------------------");

    $finish;

end

endmodule