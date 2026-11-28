
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10B-COVER
// Read-Domain FIFO Reachability
//
// Goal:
//   1. Reset both FIFO domains.
//   2. Accept exactly DEPTH writes.
//   3. Allow write-pointer synchronization into the read domain.
//   4. Accept exactly DEPTH reads.
//   5. Observe the FIFO returning to EMPTY.
//
// Shared-clock abstraction:
//   Both DUT clock inputs are connected to clk.
//
// This is a reachability test, not a universal safety proof.
// ============================================================================

module fifo_async_rd_cover_formal (
    input logic clk,
    input logic [7:0] in_data
);

    localparam int unsigned DATA_WIDTH = 8;
    localparam int unsigned DEPTH = 4;

    localparam int unsigned COUNT_WIDTH = $clog2(DEPTH + 1);

    // ========================================================================
    // Reset and stimulus signals
    // ========================================================================

    logic initialized;

    wire wr_rst_n;
    wire rd_rst_n;

    wire in_valid;
    wire out_ready;

    // ========================================================================
    // Public FIFO signals
    // ========================================================================

    wire in_ready;
    wire full;
    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Actual internal handshake observations
    // ========================================================================

    wire formal_write_fire;
    wire formal_read_fire;

    // ========================================================================
    // Accepted transaction counters
    // ========================================================================

    logic [COUNT_WIDTH-1:0] writes_seen;
    logic [COUNT_WIDTH-1:0] reads_seen;

    // Initially hold both synchronous resets asserted.
    initial begin
        initialized = 1'b0;
        writes_seen = '0;
        reads_seen = '0;
    end

    // Deassert both resets after the first modeled clock edge.
    always @(posedge clk) begin
        initialized <= 1'b1;
    end

    assign wr_rst_n = initialized;
    assign rd_rst_n = initialized;

    // Request writes until four have been accepted.
    assign in_valid =
        initialized && (writes_seen < DEPTH);

    // Begin consuming only after four writes have been accepted.
    // The FIFO must still wait for its synchronized write pointer
    // before it can advertise readable data.
    assign out_ready =
        initialized &&
        (writes_seen == DEPTH) &&
        (reads_seen < DEPTH);

    // ========================================================================
    // Device under test
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(clk),
        .rd_clk(clk),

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

        .formal_write_fire(formal_write_fire),
        .formal_read_fire(formal_read_fire)
    );

    // ========================================================================
    // Transaction accounting
    // ========================================================================

    always @(posedge clk) begin

        if (!initialized) begin

            writes_seen <= '0;
            reads_seen <= '0;

        end else begin

            if (formal_write_fire && writes_seen < DEPTH) begin
                writes_seen <= writes_seen + 1'b1;
            end

            if (formal_read_fire && reads_seen < DEPTH) begin
                reads_seen <= reads_seen + 1'b1;
            end

        end

    end

    // ========================================================================
    // Formal cover condition
    // ========================================================================

    // Reach a state where:
    //   - Both domains have left reset.
    //   - Four writes have been accepted.
    //   - Four reads have been accepted.
    //   - The read domain reports EMPTY again.

    always @(posedge clk) begin

        cover(
            initialized &&
            (writes_seen == DEPTH) &&
            (reads_seen == DEPTH) &&
            empty
        );

    end

endmodule

`default_nettype wire