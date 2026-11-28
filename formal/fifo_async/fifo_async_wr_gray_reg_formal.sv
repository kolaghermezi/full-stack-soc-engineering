`default_nettype none

// Phase 10A-2c: registered write-pointer Gray encoding.
// The read and write clocks are intentionally tied in this isolated
// single-clock proof. This DOES NOT prove independent-clock CDC behavior.
module fifo_async_wr_gray_reg_formal #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH = 4
)(
    input logic                  wr_clk,
    input logic                  wr_rst_n,
    input logic                  in_valid,
    input logic [DATA_WIDTH-1:0] in_data,
    input logic                  rd_rst_n,
    input logic                  out_ready
);
    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // Normal FIFO interface outputs.
    logic in_ready, full, out_valid, empty;
    logic [DATA_WIDTH-1:0] out_data;

    // Observe the actual registered pointers through FORMAL-only DUT ports.
    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;
    logic formal_write_fire;

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),
        // Same-clock abstraction for this local write-pointer proof only.
        .rd_clk(wr_clk),
        .rd_rst_n(rd_rst_n),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_wr_ptr_gray(formal_wr_ptr_gray),
        .formal_write_fire(formal_write_fire)
        // Remaining FORMAL observation outputs may be left unconnected.
    );

    // Independent reference expression for Gray encoding.
    function automatic logic [PTR_WIDTH-1:0] bin_to_gray(
        input logic [PTR_WIDTH-1:0] binary_value
    );
        bin_to_gray = binary_value ^ (binary_value >> 1);
    endfunction

    // Registered pointers are initially unconstrained in the formal model.
    // Once ANY write-clock edge has occurred, the DUT either reset both
    // pointers to zero or loaded consistently encoded next-pointer values.
    // Guard only the first sampled edge; do not assume the Gray relation.
    logic seen_write_edge = 1'b0;

    always @(posedge wr_clk) begin
        if (seen_write_edge) begin
            assert (
                formal_wr_ptr_gray == bin_to_gray(formal_wr_ptr_bin)
            );
        end
        seen_write_edge <= 1'b1;
    end
endmodule

`default_nettype wire
