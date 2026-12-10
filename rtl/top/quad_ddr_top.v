`timescale 1ns/1ps

module quad_ddr_top #(
    parameter CHANNEL_ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64
)(
    input wire clk,
    input wire rst,

    // =====================================
    // CHANNEL 0 HOST INTERFACE
    // =====================================
    input wire ch0_write_en,
    input wire ch0_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch0_address,
    input wire [DATA_WIDTH-1:0] ch0_write_data,

    output wire ch0_ready,
    output wire [DATA_WIDTH-1:0] ch0_read_data,
    output wire ch0_read_valid,
    output wire ch0_write_done,

    // =====================================
    // CHANNEL 1 HOST INTERFACE
    // =====================================
    input wire ch1_write_en,
    input wire ch1_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch1_address,
    input wire [DATA_WIDTH-1:0] ch1_write_data,

    output wire ch1_ready,
    output wire [DATA_WIDTH-1:0] ch1_read_data,
    output wire ch1_read_valid,
    output wire ch1_write_done,

    // =====================================
    // CHANNEL 2 HOST INTERFACE
    // =====================================
    input wire ch2_write_en,
    input wire ch2_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch2_address,
    input wire [DATA_WIDTH-1:0] ch2_write_data,

    output wire ch2_ready,
    output wire [DATA_WIDTH-1:0] ch2_read_data,
    output wire ch2_read_valid,
    output wire ch2_write_done,

    // =====================================
    // CHANNEL 3 HOST INTERFACE
    // =====================================
    input wire ch3_write_en,
    input wire ch3_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch3_address,
    input wire [DATA_WIDTH-1:0] ch3_write_data,

    output wire ch3_ready,
    output wire [DATA_WIDTH-1:0] ch3_read_data,
    output wire ch3_read_valid,
    output wire ch3_write_done
);

    // =====================================
    // INTERNAL HOST SIGNALS
    // =====================================

    wire [3:0] host_request_valid;
    wire [3:0] host_request_write;

    wire [3:0] channel_request_ready;

    wire [4*CHANNEL_ADDR_WIDTH-1:0] host_address;
    wire [4*DATA_WIDTH-1:0] host_write_data;

    // =====================================
    // CHANNEL INTERFACE TO CONTROLLER
    // =====================================

    wire [3:0] channel_memory_valid;
    wire [3:0] channel_memory_write;

    wire [4*CHANNEL_ADDR_WIDTH-1:0] channel_memory_address;
    wire [4*DATA_WIDTH-1:0] channel_memory_write_data;

    wire [3:0] channel_memory_ready;

    // =====================================
    // CONTROLLER OUTPUT SIGNALS
    // =====================================

    wire [4*DATA_WIDTH-1:0] controller_read_data;
    wire [3:0] controller_read_valid;
    wire [3:0] controller_write_done;

    // =====================================
    // CHANNEL INTERFACE OUTPUT SIGNALS
    // =====================================

    wire [4*DATA_WIDTH-1:0] interface_read_data;
    wire [3:0] interface_read_valid;
    wire [3:0] interface_write_done;


    // =====================================
    // CONNECT HOST INPUTS
    // =====================================

    assign host_request_valid = {
        (ch3_write_en | ch3_read_en),
        (ch2_write_en | ch2_read_en),
        (ch1_write_en | ch1_read_en),
        (ch0_write_en | ch0_read_en)
    };

    assign host_request_write = {
        ch3_write_en,
        ch2_write_en,
        ch1_write_en,
        ch0_write_en
    };

    assign host_address = {
        ch3_address,
        ch2_address,
        ch1_address,
        ch0_address
    };

    assign host_write_data = {
        ch3_write_data,
        ch2_write_data,
        ch1_write_data,
        ch0_write_data
    };


    // =====================================
    // FOUR INDEPENDENT CHANNELS
    // =====================================

    genvar i;

    generate

        for (i = 0; i < 4; i = i + 1) begin : CHANNELS

            // ---------------------------------
            // CHANNEL INTERFACE
            // ---------------------------------

            channel_interface #(
                .ADDR_WIDTH(CHANNEL_ADDR_WIDTH),
                .DATA_WIDTH(DATA_WIDTH)
            ) CHANNEL_IF (

                .clk(clk),
                .rst(rst),

                .request_valid(host_request_valid[i]),

                .request_write(host_request_write[i]),

                .address(
                    host_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .write_data(
                    host_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .request_ready(channel_request_ready[i]),

                .memory_valid(channel_memory_valid[i]),

                .memory_write(channel_memory_write[i]),

                .memory_address(
                    channel_memory_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .memory_write_data(
                    channel_memory_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_ready(channel_memory_ready[i]),

                .memory_read_data(
                    controller_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_read_valid(controller_read_valid[i]),

                .memory_write_done(controller_write_done[i]),

                .read_data(
                    interface_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .read_valid(interface_read_valid[i]),

                .write_done(interface_write_done[i])

            );


            // ---------------------------------
            // CHANNEL MEMORY CONTROLLER
            // ---------------------------------

            channel_controller #(
                .ADDR_WIDTH(CHANNEL_ADDR_WIDTH),
                .DATA_WIDTH(DATA_WIDTH)
            ) CHANNEL_CTRL (

                .clk(clk),
                .rst(rst),

                .memory_valid(channel_memory_valid[i]),

                .memory_write(channel_memory_write[i]),

                .memory_address(
                    channel_memory_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .memory_write_data(
                    channel_memory_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_ready(channel_memory_ready[i]),

                .memory_read_data(
                    controller_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_read_valid(controller_read_valid[i]),

                .memory_write_done(controller_write_done[i])

            );

        end

    endgenerate


    // =====================================
    // HOST OUTPUT CONNECTIONS
    // =====================================

    assign ch0_ready      = channel_request_ready[0];
    assign ch1_ready      = channel_request_ready[1];
    assign ch2_ready      = channel_request_ready[2];
    assign ch3_ready      = channel_request_ready[3];

    assign ch0_read_data  = interface_read_data[0*DATA_WIDTH +: DATA_WIDTH];
    assign ch1_read_data  = interface_read_data[1*DATA_WIDTH +: DATA_WIDTH];
    assign ch2_read_data  = interface_read_data[2*DATA_WIDTH +: DATA_WIDTH];
    assign ch3_read_data  = interface_read_data[3*DATA_WIDTH +: DATA_WIDTH];

    assign ch0_read_valid = interface_read_valid[0];
    assign ch1_read_valid = interface_read_valid[1];
    assign ch2_read_valid = interface_read_valid[2];
    assign ch3_read_valid = interface_read_valid[3];

    assign ch0_write_done = interface_write_done[0];
    assign ch1_write_done = interface_write_done[1];
    assign ch2_write_done = interface_write_done[2];
    assign ch3_write_done = interface_write_done[3];

endmodule