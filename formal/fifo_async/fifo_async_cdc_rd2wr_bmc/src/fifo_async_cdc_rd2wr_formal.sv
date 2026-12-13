
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-1a
// Read-Pointer CDC Synchronizer Verification
//
// Source domain:      rd_clk
// Destination domain: wr_clk
//
// Properties:
//   P1. Reset clears synchronization stage 1.
//   P2. Reset clears synchronization stage 2.
//   P3. Stage 1 captures the source Gray pointer.
//   P4. Stage 2 captures the preceding stage-1 value.
//
// IMPORTANT:
//   wr_clk and rd_clk are independent formal inputs.
//   Neither clock is connected to the other.
//
// This verifies the RTL state-transition relationships.
// It does not model analog metastability.
// ============================================================================

module fifo_async_cdc_rd2wr_formal #(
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
    // Derived pointer width
    // ========================================================================

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // ========================================================================
    // Public DUT signals
    // ========================================================================

    wire in_ready;
    wire full;
    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Formal observation signals
    // ========================================================================

    // Source-domain Gray read pointer.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray;

    // First destination-domain synchronizer stage.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_sync1;

    // Second destination-domain synchronizer stage.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_sync2;

    // ========================================================================
    // DUT instantiation
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (

        // Independent write and read clocks.
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),

        // Domain-specific synchronous resets.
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

        // Real internal observation signals.
        .formal_rd_ptr_gray(formal_rd_ptr_gray),

        .formal_rd_ptr_gray_sync1(formal_rd_ptr_gray_sync1),

        .formal_rd_ptr_gray_sync2(formal_rd_ptr_gray_sync2)
    );

    // ========================================================================
    // Write-clock sampling history
    // ========================================================================

    // A synchronous register's output after one rising edge should
    // equal the selected input sampled immediately before that edge.
    //
    // Clocked assertions sample the old register values before the
    // current edge's nonblocking assignments take effect.
    //
    // Therefore, use $past() to compare with the preceding wr_clk edge.

    logic wr_sample_valid;

    // Skip the initial state, which may contain arbitrary register values.
    initial wr_sample_valid = 1'b0;

    // ========================================================================
    // CDC synchronizer transition assertions
    // ========================================================================

    always @(posedge wr_clk) begin

        if (wr_sample_valid) begin

            // ================================================================
            // P1/P3: First synchronizer stage
            // ================================================================

            if (!$past(wr_rst_n)) begin

                // If reset was asserted at the preceding write-clock edge,
                // stage 1 must have been cleared.
                assert(formal_rd_ptr_gray_sync1 == '0);

            end else begin

                // Stage 1 must contain the read Gray pointer sampled
                // at the preceding write-clock edge.
                assert(
                    formal_rd_ptr_gray_sync1 ==
                    $past(formal_rd_ptr_gray)
                );

            end

            // ================================================================
            // P2/P4: Second synchronizer stage
            // ================================================================

            if (!$past(wr_rst_n)) begin

                // Write-domain reset clears the second stage.
                assert(formal_rd_ptr_gray_sync2 == '0);

            end else begin

                // Stage 2 must contain the PRIOR stage-1 value.
                //
                // It must not directly capture the source-domain pointer.
                assert(
                    formal_rd_ptr_gray_sync2 ==
                    $past(formal_rd_ptr_gray_sync1)
                );

            end

        end

        // Enable history-based checking after one destination-clock edge.
        wr_sample_valid <= 1'b1;

    end

endmodule

`default_nettype wire