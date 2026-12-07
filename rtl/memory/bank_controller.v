module bank_controller #(
    parameter ROW_WIDTH = 12,
    parameter COL_WIDTH = 10,

    parameter T_RCD = 2,
    parameter T_RP  = 2,
    parameter T_RAS = 4
)(
    input wire clk,
    input wire rst,

    // Commands
    input wire activate,
    input wire read,
    input wire write,
    input wire precharge,

    // Addresses
    input wire [ROW_WIDTH-1:0] row_address,
    input wire [COL_WIDTH-1:0] col_address,

    // Status
    output reg bank_active,
    output reg read_enable,
    output reg write_enable,

    output reg [ROW_WIDTH-1:0] active_row,
    output reg [COL_WIDTH-1:0] column_address,

    output wire ready
);

    // FSM states
    localparam IDLE       = 2'b00;
    localparam ACTIVATING = 2'b01;
    localparam ACTIVE     = 2'b10;
    localparam PRECHARGING= 2'b11;

    reg [1:0] state;

    reg [15:0] timing_count;
    reg [15:0] active_count;

    assign ready = (state == IDLE) || (state == ACTIVE);

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            bank_active <= 0;

            read_enable <= 0;
            write_enable <= 0;

            active_row <= 0;
            column_address <= 0;

            timing_count <= 0;
            active_count <= 0;

        end

        else begin

            // Default command outputs
            read_enable <= 0;
            write_enable <= 0;

            case (state)

                // BANK IDLE
                IDLE: begin

                    bank_active <= 0;
                    active_count <= 0;

                    if (activate) begin

                        active_row <= row_address;

                        timing_count <= T_RCD;
                        state <= ACTIVATING;

                    end

                end


                // ACTIVATE TO ROW ACCESS DELAY
                ACTIVATING: begin

                    if (timing_count > 1)
                        timing_count <= timing_count - 1'b1;

                    else begin

                        timing_count <= 0;

                        bank_active <= 1;

                        state <= ACTIVE;

                        active_count <= 0;

                    end

                end


                // ACTIVE ROW
                ACTIVE: begin

                    bank_active <= 1;

                    active_count <= active_count + 1'b1;

                    if (read && !write) begin

                        column_address <= col_address;

                        read_enable <= 1;

                    end

                    else if (write && !read) begin

                        column_address <= col_address;

                        write_enable <= 1;

                    end

                    if (precharge && active_count >= T_RAS-1) begin

                        timing_count <= T_RP;

                        bank_active <= 0;

                        state <= PRECHARGING;

                    end

                end


                // PRECHARGE DELAY
                PRECHARGING: begin

                    bank_active <= 0;

                    if (timing_count > 1)

                        timing_count <= timing_count - 1'b1;

                    else begin

                        timing_count <= 0;

                        state <= IDLE;

                    end

                end

            endcase

        end

    end

endmodule