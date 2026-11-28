`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// Phase 10B-3a: Read-Domain Combinational EMPTY Verification
//
// Verify:
//   P1: empty_next is produced by comparing the next Gray read pointer
//       with the synchronized Gray write pointer.
//
//   P2: Equal pointers predict EMPTY.
//
//   P3: Unequal pointers predict NOT EMPTY.
//
//   P4: An asserted EMPTY flag prevents an accepted read.
//
//   P5: An accepted read requires a valid output handshake.
//
// Clock model:
//   Independent write/read clock inputs.
//
// This harness does not verify the registered EMPTY flag transition.
// ============================================================================

module fifo_async_rd_empty_comb_formal #(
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
    // Public FIFO signals
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Internal FORMAL observation signals
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_next;

    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_sync2;

    wire formal_empty_next;

    wire formal_read_fire;

    // ========================================================================
    // Device under test
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (

        // Write domain.
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),

        .full(full),

        // Read domain.
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),

        .empty(empty),

        // Actual DUT observation ports.
        .formal_rd_ptr_gray_next(formal_rd_ptr_gray_next),

        .formal_wr_ptr_gray_sync2(formal_wr_ptr_gray_sync2),

        .formal_empty_next(formal_empty_next),

        .formal_read_fire(formal_read_fire)
    );

    // ========================================================================
    // Reference EMPTY prediction
    // ========================================================================

    wire expected_empty_next;

    assign expected_empty_next =
        (formal_rd_ptr_gray_next == formal_wr_ptr_gray_sync2);

    // ========================================================================
    // Formal assertions
    // ========================================================================

    always_comb begin

        // P1:
        // The internal EMPTY prediction must match the reference equation.
        assert(formal_empty_next == expected_empty_next);

        // P2:
        // Identical Gray pointers must predict EMPTY.
        if (formal_rd_ptr_gray_next == formal_wr_ptr_gray_sync2) begin
            assert(formal_empty_next);
        end

        // P3:
        // Different Gray pointers must predict NOT EMPTY.
        if (formal_rd_ptr_gray_next != formal_wr_ptr_gray_sync2) begin
            assert(!formal_empty_next);
        end

        // P4:
        // An empty FIFO must not accept a read.
        if (empty) begin
            assert(!formal_read_fire);
        end

        // P5:
        // An accepted read requires a valid ready/valid handshake.
        if (formal_read_fire) begin
            assert(out_valid);
            assert(out_ready);
            assert(!empty);
        end

    end

endmodule

`default_nettype wire
