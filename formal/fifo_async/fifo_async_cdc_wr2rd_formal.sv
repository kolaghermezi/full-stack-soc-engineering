
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-1b
// Write-to-Read CDC Synchronizer Verification
//
// Source clock:      wr_clk
// Destination clock: rd_clk
//
// Properties:
//   P1: Destination reset clears synchronizer Stage 1.
//   P2: Destination reset clears synchronizer Stage 2.
//   P3: Stage 1 captures the write Gray pointer.
//   P4: Stage 2 captures the preceding Stage 1 value.
//
// The two clock inputs remain independent.
//
// This harness verifies logical RTL behavior. It does not model
// metastability or analog synchronizer timing.
// ============================================================================

module fifo_async_cdc_wr2rd_formal #(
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

    // ========================================================================
    // Public FIFO interface
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Formal observation signals
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray;

    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_sync1;

    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_sync2;

    // ========================================================================
    // Device under test
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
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

        .formal_wr_ptr_gray(formal_wr_ptr_gray),

        .formal_wr_ptr_gray_sync1(formal_wr_ptr_gray_sync1),

        .formal_wr_ptr_gray_sync2(formal_wr_ptr_gray_sync2)
    );

    // ========================================================================
    // Read-clock sampling history
    // ========================================================================

    logic rd_sample_valid;

    initial rd_sample_valid = 1'b0;

    // ========================================================================
    // Synchronizer transition assertions
    // ========================================================================

    always @(posedge rd_clk) begin

        if (rd_sample_valid) begin

            // ================================================================
            // P1/P3: Stage 1
            // ================================================================

            if (!$past(rd_rst_n)) begin

                // Reset at the preceding read-clock edge
                // clears Stage 1.
                assert(formal_wr_ptr_gray_sync1 == '0);

            end else begin

                // Stage 1 captures the write Gray pointer
                // sampled on the preceding read-clock edge.
                assert(
                    formal_wr_ptr_gray_sync1 ==
                    $past(formal_wr_ptr_gray)
                );

            end

            // ================================================================
            // P2/P4: Stage 2
            // ================================================================

            if (!$past(rd_rst_n)) begin

                // Reset at the preceding read-clock edge
                // clears Stage 2.
                assert(formal_wr_ptr_gray_sync2 == '0);

            end else begin

                // Stage 2 captures the preceding Stage 1 value.
                assert(
                    formal_wr_ptr_gray_sync2 ==
                    $past(formal_wr_ptr_gray_sync1)
                );

            end

        end

        // Enable history checks after the first read-clock edge.
        rd_sample_valid <= 1'b1;

    end

endmodule

`default_nettype wire