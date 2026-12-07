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