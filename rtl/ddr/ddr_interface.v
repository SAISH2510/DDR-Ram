module ddr_interface #(
    parameter DATA_WIDTH = 32
)(
    input wire clk,
    input wire rst,

    // Write data from controller
    input wire [DATA_WIDTH-1:0] write_rise,
    input wire [DATA_WIDTH-1:0] write_fall,

    // Read data from memory
    input wire [DATA_WIDTH-1:0] read_rise,
    input wire [DATA_WIDTH-1:0] read_fall,

    // Captured write data
    output wire [DATA_WIDTH-1:0] ddr_write_rise,
    output wire [DATA_WIDTH-1:0] ddr_write_fall,

    // Combined 64-bit write data
    output wire [2*DATA_WIDTH-1:0] ddr_write_data,

    // Combined 64-bit read data
    output wire [2*DATA_WIDTH-1:0] ddr_read_data
);

    // Separate rising-edge registers
    reg [DATA_WIDTH-1:0] write_rise_reg;
    reg [DATA_WIDTH-1:0] read_rise_reg;

    // Separate falling-edge registers
    reg [DATA_WIDTH-1:0] write_fall_reg;
    reg [DATA_WIDTH-1:0] read_fall_reg;


    // ---------------------------------------------
    // RISING EDGE DATA CAPTURE
    // ---------------------------------------------

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            write_rise_reg <= 0;
            read_rise_reg  <= 0;

        end else begin

            write_rise_reg <= write_rise;
            read_rise_reg  <= read_rise;

        end

    end


    // ---------------------------------------------
    // FALLING EDGE DATA CAPTURE
    // ---------------------------------------------

    always @(negedge clk or posedge rst) begin

        if (rst) begin

            write_fall_reg <= 0;
            read_fall_reg  <= 0;

        end else begin

            write_fall_reg <= write_fall;
            read_fall_reg  <= read_fall;

        end

    end


    // ---------------------------------------------
    // OUTPUT ASSIGNMENTS
    // ---------------------------------------------

    assign ddr_write_rise = write_rise_reg;

    assign ddr_write_fall = write_fall_reg;


    // Rising-edge data occupies lower 32 bits.
    // Falling-edge data occupies upper 32 bits.

    assign ddr_write_data = {
        write_fall_reg,
        write_rise_reg
    };

    assign ddr_read_data = {
        read_fall_reg,
        read_rise_reg
    };

endmodule