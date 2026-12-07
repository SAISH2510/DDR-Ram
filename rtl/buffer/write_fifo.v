module write_fifo #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16
)(
    input wire clk,
    input wire rst,

    input wire write_en,
    input wire read_en,

    input wire [DATA_WIDTH-1:0] write_data,

    output wire [DATA_WIDTH-1:0] read_data,

    output wire full,
    output wire empty
);

fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
) WRITE_BUFFER (

    .clk(clk),
    .rst(rst),

    .wr_en(write_en),
    .rd_en(read_en),

    .din(write_data),
    .dout(read_data),

    .full(full),
    .empty(empty)

);

endmodule