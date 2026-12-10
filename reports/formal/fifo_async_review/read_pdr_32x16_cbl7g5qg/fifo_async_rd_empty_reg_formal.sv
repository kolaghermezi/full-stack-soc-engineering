
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10B-3b
// Registered Read-Domain EMPTY-Flag Transition Verification
//
// Properties:
//   P1. Synchronous read-domain reset sets EMPTY to 1.
//   P2. Otherwise, EMPTY captures the preceding empty_next value.
//
// We use a verification-only expected-value register to compare the
// actual DUT EMPTY flag against the value it should have loaded.
//
// Clock model:
//   wr_clk and rd_clk are tied together.
//
// This verifies local sequential behavior. It does not prove independent-
// clock CDC correctness.
//
// Configuration:
//   DATA_WIDTH = 8
//   DEPTH      = 4
// ============================================================================

module fifo_async_rd_empty_reg_formal #(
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
    // Public FIFO interface
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Formal observation
    // ========================================================================

    wire formal_empty_next;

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

        // Synchronous domain resets.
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

        // Actual internal EMPTY next-state signal.
        .formal_empty_next(formal_empty_next)
    );

    // ========================================================================
    // Verification-only expected state
    // ========================================================================

    logic expected_empty;

    // Indicates that the reference model has sampled one clock edge.
    logic expected_valid;

    // Suppress checking before the first modeled clock transition.
    initial expected_valid = 1'b0;

    // ========================================================================
    // Registered-state verification
    // ========================================================================

    always @(posedge rd_clk) begin

        // Compare the current registered output against the expected
        // result calculated at the preceding read-clock edge.
        if (expected_valid) begin

            assert(empty == expected_empty);

        end

        // Synchronous reset takes priority over normal state evolution.
        if (!rd_rst_n) begin

            expected_empty <= 1'b1;

        end else begin

            // Capture the DUT's combinational EMPTY prediction.
            expected_empty <= formal_empty_next;

        end

        // Enable checking after one modeled clock transition.
        expected_valid <= 1'b1;

    end

endmodule

`default_nettype wire
