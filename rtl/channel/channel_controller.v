module channel_controller #(
    parameter ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64,
    parameter ROW_WIDTH  = 6,
    parameter COL_WIDTH  = 6,
    parameter BANK_WIDTH = 2,
    parameter BANK_DEPTH = 4096
)(
    input wire clk,
    input wire rst,

    // Request from channel_interface
    input wire memory_valid,
    input wire memory_write,
    input wire [ADDR_WIDTH-1:0] memory_address,
    input wire [DATA_WIDTH-1:0] memory_write_data,

    output wire memory_ready,

    // Response to channel_interface
    output reg [DATA_WIDTH-1:0] memory_read_data,
    output reg memory_read_valid,
    output reg memory_write_done
);

    // ------------------------------------------------
    // FSM STATES
    // ------------------------------------------------

    localparam IDLE       = 3'b000;
    localparam CHECK_BANK = 3'b001;
    localparam PRECHARGE  = 3'b010;
    localparam WAIT_PRE   = 3'b011;
    localparam ACTIVATE   = 3'b100;
    localparam WAIT_ACT   = 3'b101;
    localparam COLUMN     = 3'b110;
    localparam WAIT_MEM   = 3'b111;

    reg [2:0] state;

    // ------------------------------------------------
    // REQUEST REGISTERS
    // ------------------------------------------------

    reg saved_write;

    reg [BANK_WIDTH-1:0] saved_bank;

    reg [ROW_WIDTH-1:0] saved_row;

    reg [COL_WIDTH-1:0] saved_col;

    reg [DATA_WIDTH-1:0] saved_write_data;

    wire [BANK_WIDTH-1:0] incoming_bank;

    wire [ROW_WIDTH-1:0] incoming_row;

    wire [COL_WIDTH-1:0] incoming_col;

    assign incoming_bank =
        memory_address[BANK_WIDTH-1:0];

    assign incoming_col =
        memory_address[BANK_WIDTH +: COL_WIDTH];

    assign incoming_row =
        memory_address[BANK_WIDTH+COL_WIDTH +: ROW_WIDTH];

    assign memory_ready = (state == IDLE);

    // ------------------------------------------------
    // BANK CONTROL SIGNALS
    // ------------------------------------------------

    reg [3:0] activate_cmd;
    reg [3:0] read_cmd;
    reg [3:0] write_cmd;
    reg [3:0] precharge_cmd;

    wire [3:0] bank_active;
    wire [3:0] bank_ready;

    wire [3:0] bank_read_enable;
    wire [3:0] bank_write_enable;

    wire [4*ROW_WIDTH-1:0] active_rows;

    wire [4*COL_WIDTH-1:0] bank_columns;

    // ------------------------------------------------
    // MEMORY ARRAY SIGNALS
    // ------------------------------------------------

    wire [4*DATA_WIDTH-1:0] bank_read_data;

    wire [3:0] bank_read_valid;

    wire [ROW_WIDTH+COL_WIDTH-1:0] bank_address;

    assign bank_address = {saved_row, saved_col};

    // ------------------------------------------------
    // FOUR BANK CONTROLLERS AND FOUR MEMORY ARRAYS
    // ------------------------------------------------

    genvar i;

    generate
        for (i = 0; i < 4; i = i + 1) begin : BANKS

            bank_controller #(
                .ROW_WIDTH(ROW_WIDTH),
                .COL_WIDTH(COL_WIDTH)
            ) BANK_CTRL (

                .clk(clk),
                .rst(rst),

                .activate(activate_cmd[i]),
                .read(read_cmd[i]),
                .write(write_cmd[i]),
                .precharge(precharge_cmd[i]),

                .row_address(saved_row),
                .col_address(saved_col),

                .bank_active(bank_active[i]),
                .read_enable(bank_read_enable[i]),
                .write_enable(bank_write_enable[i]),

                .active_row(
                    active_rows[i*ROW_WIDTH +: ROW_WIDTH]
                ),

                .column_address(
                    bank_columns[i*COL_WIDTH +: COL_WIDTH]
                ),

                .ready(bank_ready[i])
            );

            memory_array #(
                .DATA_WIDTH(DATA_WIDTH),
                .ADDR_WIDTH(ROW_WIDTH + COL_WIDTH),
                .DEPTH(BANK_DEPTH)
            ) BANK_MEM (

                .clk(clk),
                .rst(rst),

                .write_enable(bank_write_enable[i]),
                .read_enable(bank_read_enable[i]),

                .address(bank_address),

                .write_data(saved_write_data),

                .read_data(
                    bank_read_data[i*DATA_WIDTH +: DATA_WIDTH]
                ),

                .read_valid(bank_read_valid[i])
            );

        end
    endgenerate

    // ------------------------------------------------
    // MAIN CHANNEL CONTROLLER FSM
    // ------------------------------------------------

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            saved_write <= 0;
            saved_bank <= 0;
            saved_row <= 0;
            saved_col <= 0;
            saved_write_data <= 0;

            activate_cmd <= 0;
            read_cmd <= 0;
            write_cmd <= 0;
            precharge_cmd <= 0;

            memory_read_data <= 0;
            memory_read_valid <= 0;
            memory_write_done <= 0;

        end else begin

            // Default pulse signals
            activate_cmd <= 0;
            read_cmd <= 0;
            write_cmd <= 0;

            memory_read_valid <= 0;
            memory_write_done <= 0;

            case (state)

                // ------------------------------------
                // IDLE
                // ------------------------------------

                IDLE: begin

                    precharge_cmd <= 0;

                    if (memory_valid && memory_ready) begin

                        saved_write <= memory_write;

                        saved_bank <= incoming_bank;

                        saved_row <= incoming_row;

                        saved_col <= incoming_col;

                        saved_write_data <= memory_write_data;

                        state <= CHECK_BANK;

                    end

                end

                // ------------------------------------
                // CHECK SELECTED BANK
                // ------------------------------------

                CHECK_BANK: begin

                    if (bank_active[saved_bank]) begin

                        if (
                            active_rows[
                                saved_bank*ROW_WIDTH +: ROW_WIDTH
                            ] == saved_row
                        ) begin

                            // Row already open
                            state <= COLUMN;

                        end else begin

                            // Different row: close old row
                            state <= PRECHARGE;

                        end

                    end else begin

                        // Bank is idle
                        state <= ACTIVATE;

                    end

                end

                // ------------------------------------
                // PRECHARGE
                // ------------------------------------

                PRECHARGE: begin

                    precharge_cmd[saved_bank] <= 1'b1;

                    state <= WAIT_PRE;

                end

                // ------------------------------------
                // WAIT FOR PRECHARGE
                // ------------------------------------

                WAIT_PRE: begin

                    // Keep requesting precharge until
                    // the bank becomes inactive.
                    if (bank_active[saved_bank]) begin

                        precharge_cmd[saved_bank] <= 1'b1;

                    end else if (bank_ready[saved_bank]) begin

                        precharge_cmd <= 0;

                        state <= ACTIVATE;

                    end

                end

                // ------------------------------------
                // ACTIVATE BANK
                // ------------------------------------

                ACTIVATE: begin

                    activate_cmd[saved_bank] <= 1'b1;

                    state <= WAIT_ACT;

                end

                // ------------------------------------
                // WAIT FOR ROW ACTIVATION
                // ------------------------------------

                WAIT_ACT: begin

                    if (
                        bank_active[saved_bank] &&
                        active_rows[
                            saved_bank*ROW_WIDTH +: ROW_WIDTH
                        ] == saved_row
                    ) begin

                        state <= COLUMN;

                    end

                end

                // ------------------------------------
                // READ OR WRITE COLUMN
                // ------------------------------------

                COLUMN: begin

                    if (saved_write)
                        write_cmd[saved_bank] <= 1'b1;
                    else
                        read_cmd[saved_bank] <= 1'b1;

                    state <= WAIT_MEM;

                end

                // ------------------------------------
                // WAIT FOR MEMORY OPERATION
                // ------------------------------------

                WAIT_MEM: begin

                    if (saved_write) begin

                        if (bank_write_enable[saved_bank]) begin

                            memory_write_done <= 1'b1;

                            state <= IDLE;

                        end

                    end else begin

                        if (bank_read_valid[saved_bank]) begin

                            memory_read_data <=
                                bank_read_data[
                                    saved_bank*DATA_WIDTH +: DATA_WIDTH
                                ];

                            memory_read_valid <= 1'b1;

                            state <= IDLE;

                        end

                    end

                end

                default: state <= IDLE;

            endcase

        end

    end

endmodule