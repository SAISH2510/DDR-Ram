`timescale 1ns/1ps

module quad_ddr_top #(
    parameter CHANNEL_ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64,
    parameter FIFO_DEPTH = 16
)(
    input wire clk,
    input wire rst,

    // CHANNEL 0
    input wire ch0_write_en,
    input wire ch0_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch0_address,
    input wire [DATA_WIDTH-1:0] ch0_write_data,
    input wire ch0_read_ready,

    output wire ch0_ready,
    output wire [DATA_WIDTH-1:0] ch0_read_data,
    output wire ch0_read_valid,
    output wire ch0_write_done,

    // CHANNEL 1
    input wire ch1_write_en,
    input wire ch1_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch1_address,
    input wire [DATA_WIDTH-1:0] ch1_write_data,
    input wire ch1_read_ready,

    output wire ch1_ready,
    output wire [DATA_WIDTH-1:0] ch1_read_data,
    output wire ch1_read_valid,
    output wire ch1_write_done,

    // CHANNEL 2
    input wire ch2_write_en,
    input wire ch2_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch2_address,
    input wire [DATA_WIDTH-1:0] ch2_write_data,
    input wire ch2_read_ready,

    output wire ch2_ready,
    output wire [DATA_WIDTH-1:0] ch2_read_data,
    output wire ch2_read_valid,
    output wire ch2_write_done,

    // CHANNEL 3
    input wire ch3_write_en,
    input wire ch3_read_en,
    input wire [CHANNEL_ADDR_WIDTH-1:0] ch3_address,
    input wire [DATA_WIDTH-1:0] ch3_write_data,
    input wire ch3_read_ready,

    output wire ch3_ready,
    output wire [DATA_WIDTH-1:0] ch3_read_data,
    output wire ch3_read_valid,
    output wire ch3_write_done
);

    // Host request signals
    wire [3:0] host_write_en;
    wire [3:0] host_read_en;

    wire [4*CHANNEL_ADDR_WIDTH-1:0] host_address;
    wire [4*DATA_WIDTH-1:0] host_write_data;

    wire [3:0] host_ready;
    wire [3:0] host_read_ready;

    wire [4*DATA_WIDTH-1:0] host_read_data;
    wire [3:0] host_read_valid;
    wire [3:0] host_write_done;

    // Channel controller signals
    wire [3:0] channel_request_valid;
    wire [3:0] channel_request_write;
    wire [3:0] channel_request_ready;

    wire [4*CHANNEL_ADDR_WIDTH-1:0] channel_address;
    wire [4*DATA_WIDTH-1:0] channel_write_data;

    wire [3:0] channel_memory_valid;
    wire [3:0] channel_memory_write;
    wire [3:0] channel_memory_ready;

    wire [4*CHANNEL_ADDR_WIDTH-1:0] channel_memory_address;
    wire [4*DATA_WIDTH-1:0] channel_memory_write_data;

    wire [4*DATA_WIDTH-1:0] controller_read_data;
    wire [3:0] controller_read_valid;
    wire [3:0] controller_write_done;

    // DDR signals
    wire [4*DATA_WIDTH-1:0] ddr_write_data_bus;
    wire [3:0] ddr_write_valid;
    wire [3:0] ddr_write_ready;

    wire [4*DATA_WIDTH-1:0] ddr_read_data_bus;
    wire [3:0] ddr_read_valid;
    wire [3:0] ddr_input_ready;

    wire [4*DATA_WIDTH-1:0] interface_read_data;
    wire [3:0] interface_read_valid;
    wire [3:0] interface_write_done;

    // Host connections
    assign host_write_en = {
        ch3_write_en, ch2_write_en,
        ch1_write_en, ch0_write_en
    };

    assign host_read_en = {
        ch3_read_en, ch2_read_en,
        ch1_read_en, ch0_read_en
    };

    assign host_address = {
        ch3_address, ch2_address,
        ch1_address, ch0_address
    };

    assign host_write_data = {
        ch3_write_data, ch2_write_data,
        ch1_write_data, ch0_write_data
    };

    assign host_read_ready = {
        ch3_read_ready, ch2_read_ready,
        ch1_read_ready, ch0_read_ready
    };

    // Four independent channels
    genvar i;

    generate
        for (i = 0; i < 4; i = i + 1) begin : CHANNELS

            // -------------------------------------
            // FIFO ADAPTER
            // -------------------------------------

            channel_fifo_adapter #(
                .ADDR_WIDTH(CHANNEL_ADDR_WIDTH),
                .DATA_WIDTH(DATA_WIDTH),
                .FIFO_DEPTH(FIFO_DEPTH)
            ) FIFO_ADAPTER (

                .clk(clk),
                .rst(rst),

                .host_write_en(host_write_en[i]),
                .host_read_en(host_read_en[i]),

                .host_address(
                    host_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .host_write_data(
                    host_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .host_ready(host_ready[i]),

                .host_read_ready(host_read_ready[i]),

                .host_read_data(
                    host_read_data[i*DATA_WIDTH +: DATA_WIDTH]
                ),

                .host_read_valid(host_read_valid[i]),
                .host_write_done(host_write_done[i]),

                // Channel interface
                .channel_request_valid(channel_request_valid[i]),
                .channel_request_write(channel_request_write[i]),

                .channel_address(
                    channel_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .channel_write_data(
                    channel_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .channel_request_ready(channel_request_ready[i]),

                // Responses from channel interface
                .interface_read_data(
                    interface_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .interface_read_valid(interface_read_valid[i]),
                .interface_write_done(interface_write_done[i])

            );


            // -------------------------------------
            // DDR INTERFACE
            // -------------------------------------

            ddr_interface #(
                .DATA_WIDTH(DATA_WIDTH/2)
            ) DDR_IF (

                .clk(clk),
                .rst(rst),

                .write_rise(
                    channel_memory_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH/2
                    ]
                ),

                .write_fall(
                    channel_memory_write_data[
                        i*DATA_WIDTH + DATA_WIDTH/2 +: DATA_WIDTH/2
                    ]
                ),

                .write_valid(
                    channel_memory_valid[i] &&
                    channel_memory_write[i]
                ),

                .write_ready(ddr_input_ready[i]),

                .read_rise(
                    controller_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH/2
                    ]
                ),

                .read_fall(
                    controller_read_data[
                        i*DATA_WIDTH + DATA_WIDTH/2 +: DATA_WIDTH/2
                    ]
                ),

                .read_valid(controller_read_valid[i]),

                .ddr_write_rise(),
                .ddr_write_fall(),

                .ddr_write_data(
                    ddr_write_data_bus[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .ddr_write_valid(ddr_write_valid[i]),
                .ddr_write_ready(channel_memory_ready[i]),

                .ddr_read_data(
                    ddr_read_data_bus[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .ddr_read_valid(ddr_read_valid[i]),
                .ddr_read_ready(1'b1)

            );


            // -------------------------------------
            // CHANNEL INTERFACE
            // -------------------------------------

            channel_interface #(
                .ADDR_WIDTH(CHANNEL_ADDR_WIDTH),
                .DATA_WIDTH(DATA_WIDTH)
            ) CHANNEL_IF (

                .clk(clk),
                .rst(rst),

                .request_valid(channel_request_valid[i]),
                .request_write(channel_request_write[i]),

                .address(
                    channel_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .write_data(
                    channel_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .request_ready(channel_request_ready[i]),

                .memory_valid(channel_memory_valid[i]),
                .memory_write(channel_memory_write[i]),

                .memory_address(
                    channel_memory_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .memory_write_data(
                    channel_memory_write_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_ready(
                    channel_memory_write[i] ?
                    ddr_input_ready[i] :
                    channel_memory_ready[i]
                ),

                .memory_read_data(
                    ddr_read_data_bus[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_read_valid(ddr_read_valid[i]),
                .memory_write_done(controller_write_done[i]),

                .read_data(interface_read_data[
                    i*DATA_WIDTH +: DATA_WIDTH
                ]),

                .read_valid(interface_read_valid[i]),
                .write_done(interface_write_done[i])

            );


            // -------------------------------------
            // CHANNEL MEMORY CONTROLLER
            // -------------------------------------

            channel_controller #(
                .ADDR_WIDTH(CHANNEL_ADDR_WIDTH),
                .DATA_WIDTH(DATA_WIDTH)
            ) CHANNEL_CTRL (

                .clk(clk),
                .rst(rst),

                .memory_valid(
                    channel_memory_write[i] ?
                    ddr_write_valid[i] :
                    channel_memory_valid[i]
                ),

                .memory_write(channel_memory_write[i]),

                .memory_address(
                    channel_memory_address[
                        i*CHANNEL_ADDR_WIDTH +: CHANNEL_ADDR_WIDTH
                    ]
                ),

                .memory_write_data(
                    ddr_write_data_bus[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_ready(channel_memory_ready[i]),

                .memory_read_data(
                    controller_read_data[
                        i*DATA_WIDTH +: DATA_WIDTH
                    ]
                ),

                .memory_read_valid(controller_read_valid[i]),
                .memory_write_done(controller_write_done[i])

            );

        end
    endgenerate

    // Host outputs
    assign ch0_ready = host_ready[0];
    assign ch1_ready = host_ready[1];
    assign ch2_ready = host_ready[2];
    assign ch3_ready = host_ready[3];

    assign ch0_read_data = host_read_data[0*DATA_WIDTH +: DATA_WIDTH];
    assign ch1_read_data = host_read_data[1*DATA_WIDTH +: DATA_WIDTH];
    assign ch2_read_data = host_read_data[2*DATA_WIDTH +: DATA_WIDTH];
    assign ch3_read_data = host_read_data[3*DATA_WIDTH +: DATA_WIDTH];

    assign ch0_read_valid = host_read_valid[0];
    assign ch1_read_valid = host_read_valid[1];
    assign ch2_read_valid = host_read_valid[2];
    assign ch3_read_valid = host_read_valid[3];

    assign ch0_write_done = host_write_done[0];
    assign ch1_write_done = host_write_done[1];
    assign ch2_write_done = host_write_done[2];
    assign ch3_write_done = host_write_done[3];

endmodule

module channel_fifo_adapter #(
    parameter ADDR_WIDTH = 14,
    parameter DATA_WIDTH = 64,
    parameter FIFO_DEPTH = 16,
    parameter WRITE_FIFO_WIDTH = ADDR_WIDTH + DATA_WIDTH
)(
    input wire clk,
    input wire rst,

    // Host interface
    input wire host_write_en,
    input wire host_read_en,

    input wire [ADDR_WIDTH-1:0] host_address,
    input wire [DATA_WIDTH-1:0] host_write_data,

    output wire host_ready,

    input wire host_read_ready,

    output wire [DATA_WIDTH-1:0] host_read_data,
    output wire host_read_valid,
    output wire host_write_done,

    // Interface request outputs
    output wire channel_request_valid,
    output wire channel_request_write,

    output wire [ADDR_WIDTH-1:0] channel_address,
    output wire [DATA_WIDTH-1:0] channel_write_data,

    input wire channel_request_ready,

    // Responses from channel interface
    input wire [DATA_WIDTH-1:0] interface_read_data,
    input wire interface_read_valid,
    input wire interface_write_done
);

    // -----------------------------------------
    // WRITE FIFO
    // -----------------------------------------

    wire [WRITE_FIFO_WIDTH-1:0] write_fifo_data_out;
    wire write_fifo_full;
    wire write_fifo_empty;
    wire write_fifo_read_en;

    wire write_fifo_write_en;

    assign write_fifo_write_en =
        host_write_en && host_ready;

    write_fifo #(
        .DATA_WIDTH(WRITE_FIFO_WIDTH),
        .DEPTH(FIFO_DEPTH)
    ) WRITE_FIFO (

        .clk(clk),
        .rst(rst),

        .write_en(write_fifo_write_en),
        .read_en(write_fifo_read_en),

        .write_data({
            host_address,
            host_write_data
        }),

        .read_data(write_fifo_data_out),

        .full(write_fifo_full),
        .empty(write_fifo_empty)

    );


    // -----------------------------------------
    // WRITE FIFO TO CHANNEL STAGING
    // -----------------------------------------

    reg [ADDR_WIDTH-1:0] saved_address;
    reg [DATA_WIDTH-1:0] saved_write_data;

    reg staged_valid;
    reg fifo_read_pending;

    assign write_fifo_read_en =
        !write_fifo_empty &&
        channel_request_ready &&
        !staged_valid &&
        !fifo_read_pending;

    always @(posedge clk) begin

        if (rst) begin

            saved_address <= 0;
            saved_write_data <= 0;

            staged_valid <= 0;
            fifo_read_pending <= 0;

        end

        else begin

            // Request a FIFO read
            if (write_fifo_read_en)
                fifo_read_pending <= 1;

            // FIFO output is valid after the read clock
            if (fifo_read_pending) begin

                saved_address <=
                    write_fifo_data_out[WRITE_FIFO_WIDTH-1:DATA_WIDTH];

                saved_write_data <=
                    write_fifo_data_out[DATA_WIDTH-1:0];

                staged_valid <= 1;
                fifo_read_pending <= 0;

            end

            // Channel interface accepts staged request
            if (staged_valid && channel_request_ready)
                staged_valid <= 0;

        end

    end


    // -----------------------------------------
    // CHANNEL REQUEST SELECTION
    // -----------------------------------------

    // Queued writes have priority over new reads.
    assign channel_request_valid =
        staged_valid ||
        (
            host_read_en &&
            channel_request_ready &&
            write_fifo_empty &&
            !fifo_read_pending
        );

    assign channel_request_write = staged_valid ? 1'b1 : 1'b0;

    assign channel_address =
        staged_valid ? saved_address : host_address;

    assign channel_write_data =
        staged_valid ? saved_write_data : host_write_data;


    // -----------------------------------------
    // HOST READY
    // -----------------------------------------

    // Write requests are accepted into the FIFO.
    // Reads are accepted directly when the channel
    // is idle and no queued write is waiting.

    assign host_ready =
        host_write_en ?
            !write_fifo_full :
        host_read_en ?
            (
                channel_request_ready &&
                write_fifo_empty &&
                !staged_valid &&
                !fifo_read_pending
            ) :
            !write_fifo_full;


    // -----------------------------------------
    // READ FIFO
    // -----------------------------------------

    wire read_fifo_full;
    wire read_fifo_empty;

    wire [DATA_WIDTH-1:0] read_fifo_data_out;

    wire read_fifo_write_en;
    wire read_fifo_read_en;

    assign read_fifo_write_en = interface_read_valid;

    assign read_fifo_read_en =
        host_read_ready && !read_fifo_empty;

    read_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(FIFO_DEPTH)
    ) READ_FIFO (

        .clk(clk),
        .rst(rst),

        .write_en(read_fifo_write_en),
        .read_en(read_fifo_read_en),

        .write_data(interface_read_data),
        .read_data(read_fifo_data_out),

        .full(read_fifo_full),
        .empty(read_fifo_empty)

    );

    assign host_read_data = read_fifo_data_out;
    assign host_read_valid = !read_fifo_empty;

    assign host_write_done = interface_write_done;

endmodule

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

module fifo #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16,
    parameter PTR_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH),
    parameter COUNT_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH + 1)
)(
    input wire clk,
    input wire rst,

    input wire wr_en,
    input wire rd_en,

    input wire [DATA_WIDTH-1:0] din,

    output reg [DATA_WIDTH-1:0] dout,

    output wire full,
    output wire empty
);

    reg [DATA_WIDTH-1:0] fifo_mem [0:DEPTH-1];

    reg [PTR_WIDTH-1:0] wr_ptr;
    reg [PTR_WIDTH-1:0] rd_ptr;

    reg [COUNT_WIDTH-1:0] count;

    wire read_accept;
    wire write_accept;

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    // Accept a read only when FIFO contains data
    assign read_accept = rd_en && !empty;

    // Allow simultaneous read and write even when full
    assign write_accept =
        wr_en && (!full || read_accept);


    always @(posedge clk) begin

        if (rst) begin

            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;
            dout <= 0;

        end

        else begin

            // WRITE OPERATION
            if (write_accept) begin

                fifo_mem[wr_ptr] <= din;

                if (wr_ptr == DEPTH-1)
                    wr_ptr <= 0;

                else
                    wr_ptr <= wr_ptr + 1'b1;

            end


            // READ OPERATION
            if (read_accept) begin

                dout <= fifo_mem[rd_ptr];

                if (rd_ptr == DEPTH-1)
                    rd_ptr <= 0;

                else
                    rd_ptr <= rd_ptr + 1'b1;

            end


            // FIFO COUNT UPDATE
            case ({write_accept, read_accept})

                2'b10:
                    count <= count + 1'b1;

                2'b01:
                    count <= count - 1'b1;

                default:
                    count <= count;

            endcase

        end

    end

endmodule

module prefetch_buffer #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16
)(
    input wire clk,
    input wire rst,

    // Incoming prefetched data
    input wire prefetch_write,
    input wire [DATA_WIDTH-1:0] prefetch_data_in,

    // Request to consume prefetched data
    input wire prefetch_read,

    // Output data
    output wire [DATA_WIDTH-1:0] prefetch_data_out,

    // Status signals
    output wire data_valid,
    output wire data_ready,
    output wire full,
    output wire empty
);

    // -----------------------------------------
    // FIFO CONNECTION
    // -----------------------------------------

    fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) PREFETCH_FIFO (

        .clk(clk),
        .rst(rst),

        .wr_en(prefetch_write && data_ready),
        .rd_en(prefetch_read && data_valid),

        .din(prefetch_data_in),
        .dout(prefetch_data_out),

        .full(full),
        .empty(empty)

    );

    // -----------------------------------------
    // STATUS SIGNALS
    // -----------------------------------------

    assign data_valid = !empty;

    assign data_ready = !full;

endmodule

module read_fifo #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16
)(
    input wire clk,
    input wire rst,

    input wire write_en,
    input wire read_en,

    input wire [DATA_WIDTH-1:0] write_data,

    output wire [DATA_WIDTH-1:0] read_data,

    output wire full,
    output wire empty
);

fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
) READ_BUFFER (

    .clk(clk),
    .rst(rst),

    .wr_en(write_en),
    .rd_en(read_en),

    .din(write_data),
    .dout(read_data),

    .full(full),
    .empty(empty)

);

endmodule

module write_fifo #(
    parameter DATA_WIDTH = 64,
    parameter DEPTH = 16
)(
    input wire clk,
    input wire rst,

    input wire write_en,
    input wire read_en,

    input wire [DATA_WIDTH-1:0] write_data,

    output wire [DATA_WIDTH-1:0] read_data,

    output wire full,
    output wire empty
);

fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(DEPTH)
) WRITE_BUFFER (

    .clk(clk),
    .rst(rst),

    .wr_en(write_en),
    .rd_en(read_en),

    .din(write_data),
    .dout(read_data),

    .full(full),
    .empty(empty)

);

endmodule