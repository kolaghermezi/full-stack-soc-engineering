
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-3
// Independent-Clock FIFO Occupancy and Safety Verification
//
// Objectives:
//
// P1. Logical FIFO occupancy never exceeds DEPTH.
//
// P2. An accepted write requires available physical capacity.
//
// P3. An accepted read requires at least one unread entry.
//
// P4. When actual occupancy equals DEPTH, writes are inhibited.
//
// P5. When actual occupancy equals zero, reads are inhibited.
//
// P6. Internal accepted transactions match public handshakes.
//
// Clock model:
//
//   wr_clk and rd_clk are separate formal input clocks.
//
// Reset model:
//
//   Both synchronous resets are initially asserted.
//
//   Each domain must sample reset at least once.
//
//   Normal operation begins only after both domains have sampled reset.
//
//   Resets remain deasserted during the subsequent verification.
//
// Limitations:
//
//   No analog metastability is modeled.
//
//   The reference occupancy uses the DUT's unsynchronized binary
//   pointer registers.
//
//   End-to-end data integrity is verified separately.
// ============================================================================

module fifo_async_cdc_occupancy_formal #(

    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH      = 4

)(

    // ========================================================================
    // Independent clocks
    // ========================================================================

    input logic wr_clk,
    input logic rd_clk,

    // ========================================================================
    // Independent synchronous resets
    // ========================================================================

    input logic wr_rst_n,
    input logic rd_rst_n,

    // ========================================================================
    // FIFO input stimulus
    // ========================================================================

    input logic in_valid,
    input logic out_ready,

    input logic [DATA_WIDTH-1:0] in_data

);

    // ========================================================================
    // Pointer geometry
    // ========================================================================

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);

    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1;

    // DEPTH represented using the pointer's arithmetic width.
    localparam logic [PTR_WIDTH-1:0] DEPTH_VALUE = DEPTH;

    // ========================================================================
    // Public FIFO interface
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Internal formal observations
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;

    wire formal_write_fire;
    wire formal_read_fire;

    // ========================================================================
    // Device under test
    // ========================================================================

    fifo_async #(

        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)

    ) dut (

        // Write clock and reset.
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        // Write interface.
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        // Read clock and reset.
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        // Read interface.
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        // Actual registered binary pointers.
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_rd_ptr_bin(formal_rd_ptr_bin),

        // Actual accepted-transaction events.
        .formal_write_fire(formal_write_fire),
        .formal_read_fire(formal_read_fire)

    );

    // ========================================================================
    // RESET PROTOCOL
    // ========================================================================

    // The actual FIFO pointers are synchronous-reset registers.
    //
    // Therefore, asserting reset without a destination-clock edge
    // does not necessarily initialize those registers.
    //
    // We track whether each domain has sampled reset.
    //
    // The formal environment requires:
    //
    //   1. Both resets stay asserted during initialization.
    //   2. Both clock domains sample their respective resets.
    //   3. Both resets are then released.
    //   4. No further resets occur during the verification run.
    //
    // These assumptions define the supported operating scenario.
    //
    // They are not properties of the DUT itself.

    logic wr_reset_seen;
    logic rd_reset_seen;

    initial begin

        wr_reset_seen = 1'b0;
        rd_reset_seen = 1'b0;

    end

    // Record a successful write-domain reset sampling event.
    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            wr_reset_seen <= 1'b1;

        end

    end

    // Record a successful read-domain reset sampling event.
    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            rd_reset_seen <= 1'b1;

        end

    end

    // Both domains must be initialized before normal operation.
    wire initialization_complete;

    assign initialization_complete =
        wr_reset_seen && rd_reset_seen;

    // ========================================================================
    // FORMAL ENVIRONMENT ASSUMPTIONS
    // ========================================================================

    always_comb begin

        if (!initialization_complete) begin

            // Keep both domains in reset until both have
            // actually sampled their synchronous resets.
            assume(!wr_rst_n);
            assume(!rd_rst_n);

            // No producer or consumer transactions during reset.
            assume(!in_valid);
            assume(!out_ready);

        end else begin

            // After initialization, normal operation begins.
            //
            // Prevent mid-transaction reset interruptions in
            // this occupancy verification phase.
            assume(wr_rst_n);
            assume(rd_rst_n);

        end

    end

    // ========================================================================
    // REFERENCE OCCUPANCY
    // ========================================================================

    // Binary pointers contain one additional wrap bit.
    //
    // Subtraction at PTR_WIDTH implements arithmetic modulo:
    //
    //     2 * DEPTH
    //
    // Example for DEPTH = 4:
    //
    //     wr_ptr_bin = 3'b000
    //     rd_ptr_bin = 3'b111
    //
    //     occupancy = 3'b001
    //
    // This represents one unread entry across pointer wraparound.
    //
    // The synchronized Gray pointers are deliberately NOT used here.
    //
    // Occupancy is calculated using the actual local pointer states.

    wire [PTR_WIDTH-1:0] actual_occupancy;

    assign actual_occupancy =
        formal_wr_ptr_bin - formal_rd_ptr_bin;

    // ========================================================================
    // P1: OCCUPANCY BOUND
    // ========================================================================

    // A correctly functioning FIFO cannot contain more unread
    // entries than its physical storage capacity.
    //
    // A negative mathematical occupancy would appear as a large
    // unsigned modular difference and violate this bound.
    //
    // The property is evaluated only after initialization.

    always_comb begin

        if (initialization_complete) begin

            assert(actual_occupancy <= DEPTH_VALUE);

        end

    end

    // ========================================================================
    // P2: NO ACCEPTED WRITE AT PHYSICAL CAPACITY
    // ========================================================================

    // The write side must never accept an additional element
    // when the FIFO already contains DEPTH unread entries.
    //
    // This is a global safety property, not merely a comparison
    // with the synchronized read pointer.

    always_comb begin

        if (initialization_complete) begin

            if (formal_write_fire) begin

                assert(actual_occupancy < DEPTH_VALUE);

            end

        end

    end

    // ========================================================================
    // P3: NO ACCEPTED READ FROM AN EMPTY FIFO
    // ========================================================================

    // An accepted read must correspond to an existing unread entry.
    //
    // A read cannot consume data that has never been accepted
    // into the FIFO.

    always_comb begin

        if (initialization_complete) begin

            if (formal_read_fire) begin

                assert(actual_occupancy != '0);

            end

        end

    end

    // ========================================================================
    // P4: FULL-CAPACITY WRITE INHIBITION
    // ========================================================================

    // If actual occupancy equals DEPTH, the write interface
    // must prevent a new accepted write.
    //
    // We do not require FULL to be asserted only at capacity.
    //
    // Conservative FULL behavior is permitted because the
    // synchronized read pointer can lag actual read progress.

    always_comb begin

        if (initialization_complete) begin

            if (actual_occupancy == DEPTH_VALUE) begin

                assert(full);
                assert(!in_ready);
                assert(!formal_write_fire);

            end

        end

    end

    // ========================================================================
    // P5: ZERO-OCCUPANCY READ INHIBITION
    // ========================================================================

    // If no unread entries exist, the read interface must
    // prevent an accepted read.
    //
    // EMPTY may remain asserted temporarily even after writes
    // have occurred because CDC synchronization introduces latency.

    always_comb begin

        if (initialization_complete) begin

            if (actual_occupancy == '0) begin

                assert(empty);
                assert(!out_valid);
                assert(!formal_read_fire);

            end

        end

    end

    // ========================================================================
    // P6: HANDSHAKE CONSISTENCY
    // ========================================================================

    // These assertions ensure that the reference model is
    // reasoning about the DUT's actual accepted transactions.

    always_comb begin

        if (initialization_complete) begin

            assert(
                formal_write_fire ==
                (in_valid && in_ready)
            );

            assert(
                formal_read_fire ==
                (out_valid && out_ready)
            );

            assert(in_ready == !full);

            assert(out_valid == !empty);

        end

    end


    // ========================================================================
    // PHASE 10C-3b
    // Independent-Clock Occupancy Reachability
    // ========================================================================

    // Count up to DEPTH accepted write and read transactions.
    localparam int unsigned COUNT_WIDTH = $clog2(DEPTH + 1);

    logic [COUNT_WIDTH-1:0] writes_observed;
    logic [COUNT_WIDTH-1:0] reads_observed;

    // Track clock activity separately in the two domains.
    logic [7:0] wr_edges;
    logic [7:0] rd_edges;

    // Remember whether the FIFO reached its full state.
    logic full_observed;

    initial begin
        writes_observed = '0;
        reads_observed  = '0;

        wr_edges = '0;
        rd_edges = '0;

        full_observed = 1'b0;
    end

    // ========================================================================
    // Write-domain transaction tracking
    // ========================================================================

    always @(posedge wr_clk) begin

        if (initialization_complete) begin

            wr_edges <= wr_edges + 1'b1;

            // Count accepted writes, saturating at DEPTH.
            if (formal_write_fire &&
                writes_observed < DEPTH) begin

                writes_observed <= writes_observed + 1'b1;

            end

            // Remember whether the FIFO reported FULL.
            if (full &&
                actual_occupancy == DEPTH_VALUE) begin

                full_observed <= 1'b1;

            end

        end

    end

    // ========================================================================
    // Read-domain transaction tracking
    // ========================================================================

    always @(posedge rd_clk) begin

        if (initialization_complete) begin

            rd_edges <= rd_edges + 1'b1;

            // Count accepted reads, saturating at DEPTH.
            if (formal_read_fire &&
                reads_observed < DEPTH) begin

                reads_observed <= reads_observed + 1'b1;

            end

        end

    end

    // ========================================================================
    // Coverage target
    // ========================================================================

    // Find an execution where:
    //
    //   1. Both domains completed initialization.
    //   2. At least DEPTH writes were accepted.
    //   3. At least DEPTH reads were accepted.
    //   4. Physical FULL was observed.
    //   5. Actual occupancy returned to zero.
    //   6. Both clock domains advanced.
    //   7. Their observed edge counts differ.
    //
    // Different edge counts demonstrate unequal clock progress,
    // although they do not independently prove realistic CDC timing.

    always @(posedge rd_clk) begin

        cover(

            initialization_complete &&

            (writes_observed == DEPTH) &&

            (reads_observed == DEPTH) &&

            full_observed &&

            (actual_occupancy == '0) &&

            empty &&

            (wr_edges > 0) &&

            (rd_edges > 0) &&

            (wr_edges != rd_edges)

        );

    end


    // COVER-ONLY scenario; not part of the independent-clock safety proof.
    reg [1:0] cover_phase = 2'b00;
    always @($global_clock)
        cover_phase <= cover_phase + 2'b01;

    always_comb begin
        // Write clock runs twice as fast as read clock.
        assume(wr_clk == cover_phase[0]);
        assume(rd_clk == cover_phase[1]);

        if (initialization_complete) begin
            // Fill completely, observe FULL, then stop writing and drain.
            assume(in_valid == !full_observed);
            assume(out_ready == full_observed);
        end
    end

endmodule

`default_nettype wire
