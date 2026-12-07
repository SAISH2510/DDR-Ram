module memory_array #(
    parameter DATA_WIDTH = 64,
    parameter ADDR_WIDTH = 14,
    parameter DEPTH = 16384
)(
    input wire clk,
    input wire rst,

    // Memory control
    input wire write_enable,
    input wire read_enable,

    // Address and data
    input wire [ADDR_WIDTH-1:0] address,
    input wire [DATA_WIDTH-1:0] write_data,

    // Read output
    output reg [DATA_WIDTH-1:0] read_data,
    output reg read_valid
);

    // Memory storage
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge clk) begin

        if (rst) begin

            read_data <= 0;
            read_valid <= 0;

        end

        else begin

            // Default: no valid read response
            read_valid <= 0;

            // Check address range
            if (address < DEPTH) begin

                // WRITE OPERATION
                if (write_enable) begin

                    mem[address] <= write_data;

                end

                // READ OPERATION
                if (read_enable) begin

                    read_data <= mem[address];
                    read_valid <= 1;

                end

            end

        end

    end

endmodule