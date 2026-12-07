module command_controller #(
    parameter ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64
)(
    input wire clk,
    input wire rst,

    // Requests from four channels
    input wire [3:0] request,

    input wire [4*ADDR_WIDTH-1:0] address_bus,
    input wire [4*DATA_WIDTH-1:0] write_data_bus,
    input wire [3:0] write_enable,

    // Command output
    output reg command_valid,
    output reg command_write,

    output reg [ADDR_WIDTH-1:0] command_address,
    output reg [DATA_WIDTH-1:0] command_write_data,

    // Selected channel
    output wire [3:0] grant,

    // Receiving controller handshake
    input wire command_ready
);

    // -----------------------------------------
    // FSM STATES
    // -----------------------------------------

    localparam IDLE       = 2'b00;
    localparam WAIT_GRANT = 2'b01;
    localparam HOLD_CMD   = 2'b10;

    reg [1:0] state;

    // -----------------------------------------
    // ARBITER SIGNALS
    // -----------------------------------------

    reg [3:0] arb_request;

    wire [3:0] arb_grant;
    wire arbiter_busy;

    assign grant = arb_grant;

    // -----------------------------------------
    // SAVED REQUEST INFORMATION
    // -----------------------------------------

    reg [4*ADDR_WIDTH-1:0] saved_address_bus;

    reg [4*DATA_WIDTH-1:0] saved_write_data_bus;

    reg [3:0] saved_write_enable;

    // -----------------------------------------
    // SELECTED COMMAND
    // -----------------------------------------

    reg [ADDR_WIDTH-1:0] selected_address;

    reg [DATA_WIDTH-1:0] selected_write_data;

    reg selected_write;

    integer i;

    always @(*) begin

        selected_address = 0;
        selected_write_data = 0;
        selected_write = 0;

        for (i = 0; i < 4; i = i + 1) begin

            if (arb_grant[i]) begin

                selected_address =
                    saved_address_bus[
                        i*ADDR_WIDTH +: ADDR_WIDTH
                    ];

                selected_write_data =
                    saved_write_data_bus[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ];

                selected_write = saved_write_enable[i];

            end

        end

    end

    // -----------------------------------------
    // ROUND-ROBIN ARBITER
    // -----------------------------------------

    bus_arbiter ARBITER (

        .clk(clk),
        .rst(rst),

        .request(arb_request),

        .grant(arb_grant),
        .busy(arbiter_busy)

    );

    // -----------------------------------------
    // COMMAND CONTROLLER FSM
    // -----------------------------------------

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state <= IDLE;

            arb_request <= 0;

            saved_address_bus <= 0;
            saved_write_data_bus <= 0;
            saved_write_enable <= 0;

            command_valid <= 0;
            command_write <= 0;

            command_address <= 0;
            command_write_data <= 0;

        end else begin

            case (state)

                // ---------------------------------
                // IDLE: CAPTURE REQUESTS
                // ---------------------------------

                IDLE: begin

                    command_valid <= 0;
                    arb_request <= 0;

                    if (|request) begin

                        saved_address_bus <= address_bus;

                        saved_write_data_bus <= write_data_bus;

                        saved_write_enable <= write_enable;

                        arb_request <= request;

                        state <= WAIT_GRANT;

                    end

                end

                // ---------------------------------
                // WAIT FOR ARBITER GRANT
                // ---------------------------------

                WAIT_GRANT: begin

                    arb_request <= 0;

                    if (|arb_grant) begin

                        command_address <= selected_address;

                        command_write_data <= selected_write_data;

                        command_write <= selected_write;

                        command_valid <= 1;

                        state <= HOLD_CMD;

                    end

                end

                // ---------------------------------
                // HOLD COMMAND UNTIL ACCEPTED
                // ---------------------------------

                HOLD_CMD: begin

                    command_valid <= 1;

                    if (command_ready) begin

                        command_valid <= 0;

                        state <= IDLE;

                    end

                end

                default: begin

                    state <= IDLE;

                    command_valid <= 0;

                    arb_request <= 0;

                end

            endcase

        end

    end

endmodule