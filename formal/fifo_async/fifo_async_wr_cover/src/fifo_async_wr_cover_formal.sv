`default_nettype none

// Phase 10A coverage: demonstrate a full FIFO reached after reset and writes.
// Shared-clock abstraction; does not cover independent clock interleavings.
module fifo_async_wr_cover_formal #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH = 4
)(
    input logic wr_clk,
    input logic wr_rst_n,
    input logic in_valid,
    input logic [DATA_WIDTH-1:0] in_data,
    input logic rd_rst_n,
    input logic out_ready
);
    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    logic in_ready, full, out_valid, empty;
    logic [DATA_WIDTH-1:0] out_data;
    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;
    logic formal_write_fire;

    fifo_async #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .wr_clk(wr_clk), .wr_rst_n(wr_rst_n),
        .in_valid(in_valid), .in_ready(in_ready),
        .in_data(in_data), .full(full),
        .rd_clk(wr_clk), .rd_rst_n(rd_rst_n),
        .out_valid(out_valid), .out_ready(out_ready),
        .out_data(out_data), .empty(empty),
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_wr_ptr_gray(formal_wr_ptr_gray),
        .formal_write_fire(formal_write_fire)
    );

    logic past_valid = 1'b0;
    logic saw_reset = 1'b0;
    logic saw_write = 1'b0;

    always @(posedge wr_clk) begin
        // Require reset at the first write edge, then permit free activity.
        if (!past_valid)
            assume(!wr_rst_n);
        past_valid <= 1'b1;

        if (!wr_rst_n)
            saw_reset <= 1'b1;
        if (saw_reset && formal_write_fire)
            saw_write <= 1'b1;

        // For DEPTH=4, the write pointer's extra MSB sets on wrap-half
        // entry (four accepted writes). Full indicates all four slots used.
        // Both signals are observed after at least one valid write transaction.
        cover(saw_reset && saw_write &&
              formal_wr_ptr_bin[PTR_WIDTH-1] && full);
    end
endmodule

`default_nettype wire
