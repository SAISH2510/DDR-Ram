module prefetch_buffer #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16
)(
    input wire clk,
    input wire rst,

    // Data received from memory
    input wire prefetch_write,
    input wire [DATA_WIDTH-1:0] prefetch_data_in,

    // Request from channel
    input wire prefetch_read,

    // Output data
    output wire [DATA_WIDTH-1:0] prefetch_data_out,

    // Buffer status
    output wire full,
    output wire empty
);

fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
) PREFETCH_FIFO (

    .clk(clk),
    .rst(rst),

    .wr_en(prefetch_write),
    .rd_en(prefetch_read),

    .din(prefetch_data_in),
    .dout(prefetch_data_out),

    .full(full),
    .empty(empty)

);

endmodule