
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// Phase 10B-2b: Registered Read-Pointer Transition Verification
//
// Verify that:
//   1. Synchronous read reset clears both read-pointer registers.
//   2. Otherwise, both registers capture their respective next-state values.
//
// ABC PDR is used to establish reachable-state relationships.
//
// Clock abstraction:
//   The DUT's write and read clocks are tied to one formal clock.
//   This verifies local registered behavior, NOT asynchronous CDC correctness.
// ============================================================================

module fifo_async_rd_transition_formal #(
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

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // Public FIFO interface.
    wire in_ready;
    wire full;
    wire out_valid;
    wire empty;
    wire [DATA_WIDTH-1:0] out_data;

    // FORMAL-only read-domain observations.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray;
    wire formal_read_fire;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin_next;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_next;

    // ========================================================================
    // DUT
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        // Shared-clock abstraction.
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),

        .wr_rst_n(wr_rst_n),
        .rd_rst_n(rd_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        .formal_rd_ptr_bin(formal_rd_ptr_bin),
        .formal_rd_ptr_gray(formal_rd_ptr_gray),
        .formal_read_fire(formal_read_fire),
        .formal_rd_ptr_bin_next(formal_rd_ptr_bin_next),
        .formal_rd_ptr_gray_next(formal_rd_ptr_gray_next)
    );

    // ========================================================================
    // Verification-only expected state
    //
    // These registers capture the values that the DUT should load at each
    // read-clock edge. On the following edge, compare the DUT's registered
    // outputs against the previously captured expectations.
    // ========================================================================

    logic [PTR_WIDTH-1:0] expected_bin;
    logic [PTR_WIDTH-1:0] expected_gray;
    logic expected_valid;

    // Disable comparisons until one modeled clock transition has occurred.
    initial expected_valid = 1'b0;

    always @(posedge rd_clk) begin

        // Check the registered outcome of the preceding read-clock edge.
        if (expected_valid) begin

            // Binary read-pointer register transition.
            assert(formal_rd_ptr_bin == expected_bin);

            // Gray read-pointer register transition.
            assert(formal_rd_ptr_gray == expected_gray);

        end

        // Calculate the expected outcome of the current edge.
        if (!rd_rst_n) begin

            expected_bin <= '0;
            expected_gray <= '0;

        end else begin

            expected_bin <= formal_rd_ptr_bin_next;
            expected_gray <= formal_rd_ptr_gray_next;

        end

        // Subsequent edges may check the previous transition.
        expected_valid <= 1'b1;

    end

endmodule

`default_nettype wire
