module command_controller #(
    parameter ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64
)(
    input wire clk,
    input wire rst,

    // Four channel requests
    input wire [3:0] request,

    input wire [4*ADDR_WIDTH-1:0] address_bus,

    input wire [4*DATA_WIDTH-1:0] write_data_bus,

    input wire [3:0] write_enable,

    // Selected command
    output reg command_valid,
    output reg command_write,

    output reg [ADDR_WIDTH-1:0] command_address,

    output reg [DATA_WIDTH-1:0] command_write_data,

    output reg [3:0] grant
);

wire arbiter_busy;

bus_arbiter ARBITER (

    .request(request),
    .grant(grant),
    .busy(arbiter_busy)

);

integer i;

always @(*) begin

    command_valid = 0;
    command_write = 0;

    command_address = 0;
    command_write_data = 0;

    for (i = 0; i < 4; i = i + 1) begin

        if (grant[i]) begin

            command_valid = 1;

            command_write = write_enable[i];

            command_address =
                address_bus[i*ADDR_WIDTH +: ADDR_WIDTH];

            command_write_data =
                write_data_bus[i*DATA_WIDTH +: DATA_WIDTH];

        end

    end

end

endmodule