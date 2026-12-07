module quad_ddr_top #(
    parameter ADDR_WIDTH = 16,
    parameter DATA_WIDTH = 64,
    parameter CHANNEL_ADDR_WIDTH = 14
)(
    input wire clk,
    input wire rst,

    // Host request interface
    input wire request_valid,
    input wire write_enable,

    input wire [ADDR_WIDTH-1:0] address,
    input wire [DATA_WIDTH-1:0] write_data,

    output wire request_ready,

    // Host response interface
    output wire [DATA_WIDTH-1:0] read_data,
    output wire read_valid,
    output wire write_done
);

    // -----------------------------------------
    // ADDRESS MAPPING
    // -----------------------------------------

    wire [1:0] channel_select;

    wire [CHANNEL_ADDR_WIDTH-1:0] local_address;

    memory_mapper #(
        .ADDR_WIDTH(ADDR_WIDTH)
    ) MAPPER (

        .address(address),

        .channel_select(channel_select),

        .local_address(local_address)

    );

    // -----------------------------------------
    // CHANNEL SIGNALS
    // -----------------------------------------

    wire [3:0] channel_request_ready;

    wire [3:0] channel_memory_valid;
    wire [3:0] channel_memory_write;

    wire [4*CHANNEL_ADDR_WIDTH-1:0] channel_memory_address;

    wire [4*DATA_WIDTH-1:0] channel_memory_write_data;

    wire [3:0] channel_memory_ready;

    wire [4*DATA_WIDTH-1:0] channel_read_data;

    wire [3:0] channel_read_valid;
    wire [3:0] channel_write_done;

    // -----------------------------------------
    // HOST TRANSACTION TRACKING
    // -----------------------------------------

    reg transaction_active;

    reg [1:0] active_channel;

    wire selected_channel_ready;

    assign selected_channel_ready =
        channel_request_ready[channel_select];

    assign request_ready =
        !transaction_active && selected_channel_ready;

    // -----------------------------------------
    // FOUR CHANNELS
    // -----------------------------------------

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

                .request_valid(
                    request_valid &&
                    request_ready &&
                    (channel_select == i)
                ),

                .request_write(write_enable),

                .address(local_address),

                .write_data(write_data),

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
                    channel_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_read_valid(channel_read_valid[i]),

                .memory_write_done(channel_write_done[i]),

                .read_data(
                    channel_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .read_valid(channel_read_valid[i]),

                .write_done(channel_write_done[i])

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
                    channel_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_read_valid(channel_read_valid[i]),

                .memory_write_done(channel_write_done[i])

            );

        end

    endgenerate

    // -----------------------------------------
    // HOST TRANSACTION CONTROL
    // -----------------------------------------

    always @(posedge clk) begin

        if (rst) begin

            transaction_active <= 0;
            active_channel <= 0;

        end else begin

            // Accept a new host request
            if (
                request_valid &&
                request_ready
            ) begin

                transaction_active <= 1;

                active_channel <= channel_select;

            end

            // Complete the outstanding transaction
            else if (
                transaction_active &&
                (
                    channel_read_valid[active_channel] ||
                    channel_write_done[active_channel]
                )
            ) begin

                transaction_active <= 0;

            end

        end

    end

    // -----------------------------------------
    // HOST RESPONSE MULTIPLEXER
    // -----------------------------------------

    assign read_data =
        channel_read_data[
            active_channel*DATA_WIDTH +: DATA_WIDTH
        ];

    assign read_valid =
        transaction_active &&
        channel_read_valid[active_channel];

    assign write_done =
        transaction_active &&
        channel_write_done[active_channel];

endmodule