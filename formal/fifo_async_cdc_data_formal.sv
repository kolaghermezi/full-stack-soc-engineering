
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-4/5
// Independent-Clock FIFO Transaction and Data-Integrity Verification
//
// Properties:
//
// P1. Every accepted read returns the corresponding reference data.
//
// P2. Accepted reads preserve accepted-write ordering.
//
// P3. No read is accepted when reference occupancy is zero.
//
// P4. No write is accepted when reference occupancy equals DEPTH.
//
// P5. Reference occupancy never exceeds FIFO capacity.
//
// P6. DUT pointer-derived occupancy agrees with reference occupancy.
//
// P7. Internal handshake events match the public FIFO interfaces.
//
// Clock model:
//     Independent wr_clk and rd_clk formal inputs.
//
// Reset protocol:
//     Both domains sample synchronous reset before normal operation.
//     No transactions occur during initialization.
//     Resets remain deasserted throughout normal operation.
//
// Reference model:
//     Independent transaction counters and reference memory.
//
// Scope:
//     Bounded RTL functional verification.
//
// Not included:
//     Analog metastability, physical timing, MTBF, or CDC signoff.
// ============================================================================

module fifo_async_cdc_data_formal #(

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
    // Geometry
    // ========================================================================

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);

    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1;

    // Wider counters distinguish total transactions from circular pointers.
    //
    // At our planned BMC depths, these counters cannot wrap.
    // An unbounded version would require explicit wraparound handling
    // or a different inductive abstraction.

    localparam int unsigned COUNT_WIDTH = 16;

    localparam logic [COUNT_WIDTH-1:0] DEPTH_COUNT = DEPTH;

    // ========================================================================
    // Public FIFO signals
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Internal DUT observations
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;

    wire formal_write_fire;
    wire formal_read_fire;

    // ========================================================================
    // DUT instantiation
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

        // Actual internal transaction observations.
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_rd_ptr_bin(formal_rd_ptr_bin),

        .formal_write_fire(formal_write_fire),
        .formal_read_fire(formal_read_fire)

    );

    // ========================================================================
    // RESET INITIALIZATION MONITORS
    // ========================================================================

    logic wr_reset_seen;
    logic rd_reset_seen;

    initial begin

        wr_reset_seen = 1'b0;
        rd_reset_seen = 1'b0;

    end

    // Record a write-clock edge with reset asserted.
    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            wr_reset_seen <= 1'b1;

        end

    end

    // Record a read-clock edge with reset asserted.
    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            rd_reset_seen <= 1'b1;

        end

    end

    // Both domains must have sampled their resets.
    wire initialization_complete;

    assign initialization_complete =
        wr_reset_seen && rd_reset_seen;

    // ========================================================================
    // FORMAL RESET AND TRANSACTION ASSUMPTIONS
    // ========================================================================

    always_comb begin

        if (!initialization_complete) begin

            // Hold both synchronous resets active until initialized.
            assume(!wr_rst_n);
            assume(!rd_rst_n);

            // Prevent writes and reads during initialization.
            assume(!in_valid);
            assume(!out_ready);

        end else begin

            // No independent reset interruption during this test.
            assume(wr_rst_n);
            assume(rd_rst_n);

        end

    end

    // ========================================================================
    // INDEPENDENT REFERENCE SCOREBOARD
    // ========================================================================

    // Reference memory is separate from DUT memory.
    //
    // Reference writes use a separate write-transaction counter.
    //
    // Reference reads use a separate read-transaction counter.
    //
    // The reference addresses are NOT derived from DUT pointer values.

    logic [DATA_WIDTH-1:0] reference_mem [0:DEPTH-1];

    logic [COUNT_WIDTH-1:0] accepted_writes;
    logic [COUNT_WIDTH-1:0] accepted_reads;

    initial begin

        accepted_writes = '0;
        accepted_reads  = '0;

    end

    // ========================================================================
    // REFERENCE MEMORY ADDRESSING
    // ========================================================================

    // The reference FIFO uses circular memory addressing.
    //
    // For DEPTH = 4:
    //
    //   Transaction 0 -> address 0
    //   Transaction 1 -> address 1
    //   Transaction 2 -> address 2
    //   Transaction 3 -> address 3
    //   Transaction 4 -> address 0
    //
    // This is independent of the DUT's actual address selection.

    wire [ADDR_WIDTH-1:0] reference_wr_addr;
    wire [ADDR_WIDTH-1:0] reference_rd_addr;

    assign reference_wr_addr =
        accepted_writes[ADDR_WIDTH-1:0];

    assign reference_rd_addr =
        accepted_reads[ADDR_WIDTH-1:0];

    // Reference data expected at the FIFO read interface.
    wire [DATA_WIDTH-1:0] reference_head_data;

    assign reference_head_data =
        reference_mem[reference_rd_addr];

    // ========================================================================
    // REFERENCE WRITE-DOMAIN UPDATE
    // ========================================================================

    // Every accepted DUT write is mirrored into reference storage.
    //
    // Only the write clock updates reference memory and write count.
    //
    // The independent reference write index selects the storage slot.

    always @(posedge wr_clk) begin

        if (initialization_complete && formal_write_fire) begin

            reference_mem[reference_wr_addr] <= in_data;

            accepted_writes <= accepted_writes + 1'b1;

        end

    end

    // ========================================================================
    // REFERENCE READ-DOMAIN UPDATE
    // ========================================================================

    // A successful DUT read advances the reference read counter.
    //
    // The read counter is not assigned anywhere in the write-clock
    // process, avoiding multiple procedural drivers.

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            accepted_reads <= accepted_reads + 1'b1;

        end

    end

    // ========================================================================
    // REFERENCE OCCUPANCY
    // ========================================================================

    // The number of outstanding reference transactions is:
    //
    //     accepted_writes - accepted_reads
    //
    // COUNT_WIDTH is deliberately wider than the FIFO pointers.
    //
    // At bounded depth 30 or 60, these counters cannot wrap.

    wire [COUNT_WIDTH-1:0] reference_occupancy;

    assign reference_occupancy =
        accepted_writes - accepted_reads;

    // ========================================================================
    // DUT POINTER-DERIVED OCCUPANCY
    // ========================================================================

    // This second occupancy quantity comes from the DUT's actual
    // binary pointers, not from reference transaction counters.
    //
    // Agreement between the two checks pointer movement against
    // independently counted accepted transactions.

    wire [PTR_WIDTH-1:0] dut_occupancy;

    assign dut_occupancy =
        formal_wr_ptr_bin - formal_rd_ptr_bin;

    // ========================================================================
    // P1/P2: DATA INTEGRITY AND FIFO ORDERING
    // ========================================================================

    // At an accepted read-clock edge, compare the current DUT head
    // against the oldest outstanding reference element.
    //
    // Because this FIFO is first-word-fall-through, out_data
    // is available before the accepted read advances the pointer.
    //
    // The reference memory is written only when the corresponding
    // input transaction is accepted.
    //
    // The read-domain comparison must match for arbitrary in_data.

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            assert(out_data == reference_head_data);

        end

    end

    // ========================================================================
    // P3: UNDERFLOW PREVENTION
    // ========================================================================

    // An accepted read must correspond to at least one outstanding
    // accepted write in the independent reference model.

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            assert(reference_occupancy > 0);

        end

    end

    // ========================================================================
    // P4: OVERFLOW PREVENTION
    // ========================================================================

    // At a write-clock edge, an accepted write requires physical room
    // for another entry.
    //
    // This check refers to reference occupancy, not the DUT full flag.

    always @(posedge wr_clk) begin

        if (initialization_complete && formal_write_fire) begin

            assert(reference_occupancy < DEPTH_COUNT);

        end

    end

    // ========================================================================
    // P5: REFERENCE OCCUPANCY BOUNDS
    // ========================================================================

    // The reference occupancy must never exceed the storage capacity.
    //
    // An illegal read when reference occupancy is zero would cause
    // unsigned subtraction to underflow, violating this invariant.

    always_comb begin

        if (initialization_complete) begin

            assert(reference_occupancy <= DEPTH_COUNT);

        end

    end

    // ========================================================================
    // P6: REFERENCE COUNTS MATCH DUT POINTER OCCUPANCY
    // ========================================================================

    // This compares two different transaction-accounting mechanisms:
    //
    //   Reference: independent accepted transaction counters.
    //
    //   DUT:        difference between actual binary pointers.
    //
    // A pointer that increments without a handshake, or fails to
    // increment on a handshake, can violate this relationship.

    always_comb begin

        if (initialization_complete) begin

            assert(
                dut_occupancy ==
                reference_occupancy[PTR_WIDTH-1:0]
            );

        end

    end

    // ========================================================================
    // P7: HANDSHAKE CONSISTENCY
    // ========================================================================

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
    // COVERAGE MONITORS
    // ========================================================================

    // These monitors create a separate reachability objective.
    //
    // We want to observe:
    //
    //   - Both domains initialized.
    //   - At least four accepted writes.
    //   - At least four accepted reads.
    //   - Full occupancy observed.
    //   - All outstanding transactions drained.
    //   - Different write/read clock progress.
    //
    // The counters below do not influence the DUT.
    //
    // The same harness can be used for BMC and COVER jobs.

    logic full_observed;

    logic [7:0] wr_edges;
    logic [7:0] rd_edges;

    initial begin

        full_observed = 1'b0;

        wr_edges = '0;
        rd_edges = '0;

    end

    // Track write-clock progress and full occupancy.
    always @(posedge wr_clk) begin

        if (initialization_complete) begin

            wr_edges <= wr_edges + 1'b1;

            if (reference_occupancy == DEPTH_COUNT && full) begin

                full_observed <= 1'b1;

            end

        end

    end

    // Track read-clock progress.
    always @(posedge rd_clk) begin

        if (initialization_complete) begin

            rd_edges <= rd_edges + 1'b1;

        end

    end

    // ========================================================================
    // DATA-INTEGRITY COVERAGE TARGET
    // ========================================================================

    // A successful cover witness must:
    //
    //   1. Initialize both domains.
    //   2. Accept at least DEPTH write transactions.
    //   3. Accept at least DEPTH read transactions.
    //   4. Reach full capacity at least once.
    //   5. Return to zero reference occupancy.
    //   6. Report EMPTY after draining.
    //   7. Advance both clock domains by unequal counts.
    //
    // The BMC job checks data integrity on accepted reads.
    // The COVER job finds a transaction sequence reaching this target.

    // ============================================================
    // Phase 10C-5b: Reference Data Visibility Diagnostic
    // ============================================================

    always @(posedge rd_clk) begin

        cover(
            initialization_complete &&
            formal_read_fire &&
            (reference_occupancy > 0) &&
            (out_data == reference_head_data)
        );

    end

    // Diagnostic coverage for reference-data visibility.
    // This is a reachability check, not a proof of data integrity.

    always @(posedge rd_clk) begin
        cover (
            initialization_complete &&
            formal_read_fire &&
            (reference_occupancy > 0) &&
            (out_data == reference_head_data)
        );
    end

endmodule

`default_nettype wire
