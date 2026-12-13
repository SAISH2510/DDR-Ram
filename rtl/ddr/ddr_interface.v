`timescale 1ns/1ps

module ddr_interface #(
    parameter DATA_WIDTH = 32
)(
    input wire clk,
    input wire rst,

    // =====================================
    // WRITE INPUT
    // =====================================

    input wire [DATA_WIDTH-1:0] write_rise,
    input wire [DATA_WIDTH-1:0] write_fall,

    input wire write_valid,
    output wire write_ready,

    // =====================================
    // READ INPUT
    // =====================================

    input wire [DATA_WIDTH-1:0] read_rise,
    input wire [DATA_WIDTH-1:0] read_fall,

    input wire read_valid,

    // =====================================
    // DDR WRITE OUTPUT
    // =====================================

    output wire [DATA_WIDTH-1:0] ddr_write_rise,
    output wire [DATA_WIDTH-1:0] ddr_write_fall,

    output reg [2*DATA_WIDTH-1:0] ddr_write_data,
    output reg ddr_write_valid,

    input wire ddr_write_ready,

    // =====================================
    // DDR READ OUTPUT
    // =====================================

    output reg [2*DATA_WIDTH-1:0] ddr_read_data,
    output reg ddr_read_valid,

    input wire ddr_read_ready
);

    // =====================================
    // INTERNAL REGISTERS
    // =====================================

    reg [DATA_WIDTH-1:0] write_rise_reg;
    reg [DATA_WIDTH-1:0] write_fall_reg;

    reg [DATA_WIDTH-1:0] read_rise_reg;
    reg [DATA_WIDTH-1:0] read_fall_reg;

    reg write_pending;
    reg read_pending;


    // =====================================
    // INPUT READY SIGNALS
    // =====================================

    assign write_ready =
        !write_pending && !ddr_write_valid;


    // =====================================
    // RISING EDGE PROCESSING
    // =====================================

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            write_rise_reg <= 0;
            read_rise_reg  <= 0;

            write_pending <= 0;
            read_pending  <= 0;

            ddr_write_data <= 0;
            ddr_write_valid <= 0;

            ddr_read_data <= 0;
            ddr_read_valid <= 0;

        end

        else begin

            // ---------------------------------
            // WRITE OUTPUT HANDSHAKE
            // ---------------------------------

            if (ddr_write_valid && ddr_write_ready)
                ddr_write_valid <= 0;


            // ---------------------------------
            // COMPLETE DDR WRITE WORD
            // ---------------------------------

            if (write_pending && !ddr_write_valid) begin

                ddr_write_data <= {
                    write_fall_reg,
                    write_rise_reg
                };

                ddr_write_valid <= 1;

                write_pending <= 0;

            end

            // ---------------------------------
            // ACCEPT NEW WRITE REQUEST
            // ---------------------------------

            else if (write_valid && write_ready) begin

                write_rise_reg <= write_rise;

                write_pending <= 1;

            end


            // ---------------------------------
            // READ OUTPUT HANDSHAKE
            // ---------------------------------

            if (ddr_read_valid && ddr_read_ready)
                ddr_read_valid <= 0;


            // ---------------------------------
            // COMPLETE DDR READ WORD
            // ---------------------------------

            if (read_pending && !ddr_read_valid) begin

                ddr_read_data <= {
                    read_fall_reg,
                    read_rise_reg
                };

                ddr_read_valid <= 1;

                read_pending <= 0;

            end

            // ---------------------------------
            // CAPTURE NEW READ REQUEST
            // ---------------------------------

            else if (read_valid && !read_pending &&
                     !ddr_read_valid) begin

                read_rise_reg <= read_rise;

                read_pending <= 1;

            end

        end

    end


    // =====================================
    // FALLING EDGE PROCESSING
    // =====================================

    always @(negedge clk or posedge rst) begin

        if (rst) begin

            write_fall_reg <= 0;
            read_fall_reg <= 0;

        end

        else begin

            // Capture falling-edge write data
            if (write_pending)
                write_fall_reg <= write_fall;

            // Capture falling-edge read data
            if (read_pending)
                read_fall_reg <= read_fall;

        end

    end


    // =====================================
    // OUTPUT ASSIGNMENTS
    // =====================================

    assign ddr_write_rise = write_rise_reg;

    assign ddr_write_fall = write_fall_reg;

endmodule