module memory_mapper #(
    parameter ADDR_WIDTH = 16
)(
    input  wire [ADDR_WIDTH-1:0] address,

    output wire [1:0] channel_select,
    output wire [ADDR_WIDTH-3:0] local_address
);

assign channel_select = address[1:0];

assign local_address = address[ADDR_WIDTH-1:2];

endmodule