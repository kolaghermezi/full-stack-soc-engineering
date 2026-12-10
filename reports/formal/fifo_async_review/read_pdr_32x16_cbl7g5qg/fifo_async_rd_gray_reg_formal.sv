
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10B-2c
// Registered Read-Pointer Gray-Code Invariant
//
// Property:
//   rd_ptr_gray == (rd_ptr_bin ^ (rd_ptr_bin >> 1))
//
// The property is checked after one modeled read-clock edge.
//
// The DUT's write and read clocks are tied together for this local proof.
// Independent-clock behavior will be addressed in Phase 10C.
// ============================================================================

module fifo_async_rd_gray_reg_formal #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH      = 4
)(
    input logic wr_clk,
    input logic rd_clk,
    input logic wr_rst_n,
    input logic rd_rst_n,

    input logic in_valid,
    input logic out_ready,

    input logic [DATA_WIDTH-1:0] in_data
);

    // ========================================================================
    // Pointer geometry
    // ========================================================================

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // ========================================================================
    // Public DUT outputs
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // FORMAL observation signals
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray;

    // ========================================================================
    // Device under test
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (

        // Shared-clock abstraction.
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),

        // Independent synchronous resets.
        .wr_rst_n(wr_rst_n),
        .rd_rst_n(rd_rst_n),

        // Write interface.
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        // Read interface.
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        // Registered read-pointer observation ports.
        .formal_rd_ptr_bin(formal_rd_ptr_bin),
        .formal_rd_ptr_gray(formal_rd_ptr_gray)
    );

    // ========================================================================
    // Expected Gray encoding of the actual registered binary pointer
    // ========================================================================

    wire [PTR_WIDTH-1:0] expected_gray;

    assign expected_gray =
        formal_rd_ptr_bin ^ (formal_rd_ptr_bin >> 1);

    // ========================================================================
    // Formal sampling initialization
    // ========================================================================

    // The pointer registers need not have defined initial values.
    //
    // After the first read-clock edge, both registered pointers have
    // either been reset together or loaded their corresponding next states.
    //
    // Ignore the initial sample and enable the invariant check afterward.

    logic sampled_once;

    initial sampled_once = 1'b0;

    always @(posedge rd_clk) begin

        if (sampled_once) begin

            // Registered read-pointer Gray-code invariant.
            assert(formal_rd_ptr_gray == expected_gray);

        end

        sampled_once <= 1'b1;

    end

endmodule

`default_nettype wire
