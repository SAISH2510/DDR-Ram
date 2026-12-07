module prefetch_buffer #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16
)(
    input wire clk,
    input wire rst,

    // Incoming prefetched data
    input wire prefetch_write,
    input wire [DATA_WIDTH-1:0] prefetch_data_in,

    // Request to consume prefetched data
    input wire prefetch_read,

    // Output data
    output wire [DATA_WIDTH-1:0] prefetch_data_out,

    // Status signals
    output wire data_valid,
    output wire data_ready,
    output wire full,
    output wire empty
);

    // -----------------------------------------
    // FIFO CONNECTION
    // -----------------------------------------

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) PREFETCH_FIFO (

        .clk(clk),
        .rst(rst),

        .wr_en(prefetch_write && data_ready),
        .rd_en(prefetch_read && data_valid),

        .din(prefetch_data_in),
        .dout(prefetch_data_out),

        .full(full),
        .empty(empty)

    );

    // -----------------------------------------
    // STATUS SIGNALS
    // -----------------------------------------

    assign data_valid = !empty;

    assign data_ready = !full;

endmodule