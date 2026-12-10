`default_nettype none
module fifo_async_watched_order_formal #(
    parameter integer DATA_WIDTH=32,
    parameter integer DEPTH=16
)(
    input wire wr_clk, rd_clk, wr_rst_n, rd_rst_n,
    input wire in_valid, out_ready,
    input wire [DATA_WIDTH-1:0] in_data
);
    localparam integer PW=$clog2(DEPTH)+1;
    localparam [PW-1:0] CAPACITY=DEPTH;
    wire in_ready, out_valid, full, empty;
    wire [DATA_WIDTH-1:0] out_data;
    wire [PW-1:0] dut_w, dut_r;
    wire dut_write, dut_read;
    fifo_async #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .wr_clk(wr_clk), .rd_clk(rd_clk),
        .wr_rst_n(wr_rst_n), .rd_rst_n(rd_rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data), .full(full),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .empty(empty),
        .formal_wr_ptr_bin(dut_w), .formal_rd_ptr_bin(dut_r),
        .formal_write_fire(dut_write), .formal_read_fire(dut_read)
    );
    reg wr_reset_seen=0, rd_reset_seen=0;
    always @(posedge wr_clk) if (!wr_rst_n) wr_reset_seen<=1;
    always @(posedge rd_clk) if (!rd_rst_n) rd_reset_seen<=1;
    wire initialized=wr_reset_seen && rd_reset_seen;
    always @* begin
        if (!initialized) begin
            assume(!wr_rst_n); assume(!rd_rst_n);
            assume(!in_valid); assume(!out_ready);
        end else begin
            assume(wr_rst_n); assume(rd_rst_n);
        end
    end

    // Ghost counts come from public handshakes, not DUT pointers.
    // Modulus is 2*DEPTH. No unsigned ordering comparison is used.
    reg [PW-1:0] writes=0, reads=0;
    wire [PW-1:0] occupancy=writes-reads;
    wire write_fire=in_valid && in_ready;
    wire read_fire=out_valid && out_ready;

    // Select an arbitrary accepted write at any time, once per trace.
    // No fairness or forced selection is assumed for the safety proof.
    (* anyseq *) reg choose_write;
    reg watched=0, consumed=0;
    reg [PW-1:0] watched_ordinal;
    reg [DATA_WIDTH-1:0] watched_data;
    wire select_fire=initialized && write_fire && !watched && choose_write;
    wire consume_fire=initialized && read_fire && watched && !consumed
                      && (reads==watched_ordinal);

    always @(posedge wr_clk) begin
        if (initialized && write_fire) begin
            assert(occupancy < CAPACITY);
            writes <= writes+1'b1;
            if (select_fire) begin
                watched<=1;
                watched_ordinal<=writes;
                watched_data<=in_data;
            end
        end
    end
    always @(posedge rd_clk) begin
        if (initialized && read_fire) begin
            assert(occupancy != 0);
            reads <= reads+1'b1;
            if (consume_fire) begin
                assert(out_data == watched_data);
                consumed<=1;
            end
        end
        // Reachability of a selected word's actual read and comparison.
        cover(consume_fire);
    end
    always @* begin
        if (initialized) begin
            assert(occupancy <= CAPACITY);
            assert(dut_write == write_fire);
            assert(dut_read == read_fire);
            assert(dut_w == writes);
            assert(dut_r == reads);
        end
    end
    // While the selected word is pending, the writer must not return
    // to its ordinal: capacity prevents a full 2*DEPTH lap before read.
    always @* begin
        if (initialized && watched && !consumed) begin
            assert((writes-watched_ordinal) != 0);
        end
    end
endmodule
`default_nettype wire
