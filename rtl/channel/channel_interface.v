module channel_interface #(
    parameter ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64
)(
    input wire clk,
    input wire rst,

    // Host/channel request interface
    input wire request_valid,
    input wire request_write,

    input wire [ADDR_WIDTH-1:0] address,
    input wire [DATA_WIDTH-1:0] write_data,

    output wire request_ready,

    // Memory controller request interface
    output wire memory_valid,
    output reg memory_write,

    output reg [ADDR_WIDTH-1:0] memory_address,
    output reg [DATA_WIDTH-1:0] memory_write_data,

    input wire memory_ready,

    // Memory controller response interface
    input wire [DATA_WIDTH-1:0] memory_read_data,
    input wire memory_read_valid,
    input wire memory_write_done,

    // Response to channel
    output reg [DATA_WIDTH-1:0] read_data,
    output reg read_valid,
    output reg write_done
);

    // FSM states
    localparam IDLE       = 2'b00;
    localparam ISSUE      = 2'b01;
    localparam WAIT_READ  = 2'b10;
    localparam WAIT_WRITE = 2'b11;

    reg [1:0] state;

    // Accept new request only when idle
    assign request_ready = (state == IDLE);

    // Keep memory request active until accepted
    assign memory_valid = (state == ISSUE);


    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            memory_write <= 0;
            memory_address <= 0;
            memory_write_data <= 0;

            read_data <= 0;
            read_valid <= 0;
            write_done <= 0;

        end

        else begin

            // Default response pulses
            read_valid <= 0;
            write_done <= 0;

            case (state)

                // --------------------------------
                // IDLE: Accept a new request
                // --------------------------------

                IDLE: begin

                    if (request_valid && request_ready) begin

                        memory_write <= request_write;

                        memory_address <= address;

                        memory_write_data <= write_data;

                        state <= ISSUE;

                    end

                end


                // --------------------------------
                // ISSUE: Send request to memory
                // --------------------------------

                ISSUE: begin

                    if (memory_valid && memory_ready) begin

                        if (memory_write)
                            state <= WAIT_WRITE;

                        else
                            state <= WAIT_READ;

                    end

                end


                // --------------------------------
                // WAIT_READ: Receive read response
                // --------------------------------

                WAIT_READ: begin

                    if (memory_read_valid) begin

                        read_data <= memory_read_data;

                        read_valid <= 1;

                        state <= IDLE;

                    end

                end


                // --------------------------------
                // WAIT_WRITE: Receive write response
                // --------------------------------

                WAIT_WRITE: begin

                    if (memory_write_done) begin

                        write_done <= 1;

                        state <= IDLE;

                    end

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule