module bus_arbiter (
    input wire clk,
    input wire rst,

    input wire [3:0] request,

    output reg [3:0] grant,
    output wire busy
);

    reg [1:0] priority_ptr;

    reg [3:0] next_grant;

    integer i;
    integer index;

    reg found;

    // -----------------------------------------
    // ROUND-ROBIN ARBITRATION
    // -----------------------------------------

    always @(*) begin

        next_grant = 4'b0000;
        found = 1'b0;

        // Search from the current priority pointer
        for (i = 0; i < 4; i = i + 1) begin

            index = (priority_ptr + i) % 4;

            if (!found && request[index]) begin

                next_grant[index] = 1'b1;
                found = 1'b1;

            end

        end

    end

    // -----------------------------------------
    // GRANT REGISTER
    // -----------------------------------------

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            priority_ptr <= 2'd0;
            grant <= 4'b0000;

        end else begin

            grant <= next_grant;

            // Move priority to the channel
            // following the granted channel.

            if (|next_grant) begin

                case (next_grant)

                    4'b0001: priority_ptr <= 2'd1;
                    4'b0010: priority_ptr <= 2'd2;
                    4'b0100: priority_ptr <= 2'd3;
                    4'b1000: priority_ptr <= 2'd0;

                    default: priority_ptr <= priority_ptr;

                endcase

            end

        end

    end

    assign busy = |grant;

endmodule