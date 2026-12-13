// Generated from rtl/common/fifo_sync.sv; proof observation ports only.
module fifo_sync_instrumented #(
    parameter int unsigned DATA_WIDTH = 32,
    parameter int unsigned DEPTH      = 16
)(
    input  logic                         clk,
    input  logic                         rst_n,

    input  logic                         in_valid,
    output logic                         in_ready,
    input  logic [DATA_WIDTH-1:0]        in_data,

    output logic                         out_valid,
    input  logic                         out_ready,
    output logic [DATA_WIDTH-1:0]        out_data,

    output logic                         full,
    output logic                         empty,
    output logic [$clog2(DEPTH+1)-1:0]   occupancy,
    input  logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] proof_addr,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] proof_wr_ptr,
    output logic [((DEPTH <= 1) ? 1 : $clog2(DEPTH))-1:0] proof_rd_ptr,
    output logic [DATA_WIDTH-1:0] proof_mem_word
    //output logic [COUNT_DEPTH-1:0]     occupancy --> declaring localparam inside module body isn't available to size a port declaration appearing before it
);

    localparam int unsigned PTR_WIDTH =
        (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    localparam int unsigned COUNT_WIDTH =
        $clog2(DEPTH + 1);

    localparam logic [PTR_WIDTH-1:0] LAST_ADDR =
        PTR_WIDTH'(DEPTH - 1);

    localparam logic [COUNT_WIDTH-1:0] DEPTH_COUNT =
        COUNT_WIDTH'(DEPTH);

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic write_fire;
    logic read_fire;

    assign empty = (occupancy == 0);
    assign full  = (occupancy == DEPTH_COUNT);

    assign in_ready  = !full;
    assign out_valid = !empty;

    assign write_fire = in_valid && in_ready;
    assign read_fire  = out_valid && out_ready;

    // Verification-only observation ports; no changes to functional logic.
    assign proof_wr_ptr = wr_ptr;
    assign proof_rd_ptr = rd_ptr;
    assign proof_mem_word = mem[proof_addr];

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            wr_ptr    <= '0;
            rd_ptr    <= '0;
            occupancy <= '0;
            out_data  <= '0;
        end else begin

            // Memory write
            if (write_fire) begin
                mem[wr_ptr] <= in_data;
            end

            // Memory read
            if (read_fire) begin
                out_data <= mem[rd_ptr];
            end

            // Write pointer update
            if (write_fire) begin
                if (wr_ptr == LAST_ADDR)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;
            end

            // Read pointer update
            if (read_fire) begin
                if (rd_ptr == LAST_ADDR)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;
            end

            // Occupancy update
            case ({write_fire, read_fire})
                2'b10: occupancy <= occupancy + 1'b1;
                2'b01: occupancy <= occupancy - 1'b1;
                default: ;
            endcase
        end
    end

endmodule

