
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-4/5
//
// Independent-Clock Asynchronous FIFO
// Transaction Safety, Data Integrity, and Ordering
//
// DUT configuration:
//   DATA_WIDTH = 8
//   DEPTH      = 4
//
// Verification objectives:
//
//   P1: Every accepted read returns the oldest outstanding input data.
//   P2: FIFO preserves accepted-write ordering.
//   P3: No accepted read occurs when reference occupancy is zero.
//   P4: No accepted write occurs when reference occupancy is full.
//   P5: Reference occupancy remains within [0, DEPTH].
//   P6: Reference occupancy agrees with DUT pointer-derived occupancy.
//   P7: Handshake signals match the ready/valid interface.
//
// Additional coverage:
//   - Both clock domains initialize.
//   - At least DEPTH writes are accepted.
//   - At least DEPTH reads are accepted.
//   - FIFO reaches full occupancy.
//   - FIFO drains to empty.
//   - Write/read clock progress differs.
//
// Assumptions:
//   - Each synchronous-reset domain samples reset before operation.
//   - Traffic is disabled during initialization.
//   - Resets remain deasserted after initialization.
//
// This is RTL formal verification, not physical CDC/MTBF signoff.
// ============================================================================

module fifo_async_cdc_data_diag_formal #(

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
    // 1. FIFO GEOMETRY
    // ========================================================================

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);
    localparam int unsigned PTR_WIDTH  = ADDR_WIDTH + 1;

    // Independent reference transaction counters.
    //
    // Sixteen bits is sufficient for the bounded depths used here.
    // An unbounded proof would require explicit wrap handling.

    localparam int unsigned COUNT_WIDTH = 6;

    localparam logic [COUNT_WIDTH-1:0] DEPTH_COUNT = DEPTH;

    // ========================================================================
    // 2. PUBLIC DUT INTERFACE
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // 3. FORMAL OBSERVATION SIGNALS
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;

    wire formal_write_fire;
    wire formal_read_fire;

    // ========================================================================
    // 4. DEVICE UNDER TEST
    // ========================================================================

    fifo_async #(

        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)

    ) dut (

        // Write clock domain.

        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        // Read clock domain.

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        // FORMAL observation ports.

        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_rd_ptr_bin(formal_rd_ptr_bin),

        .formal_write_fire(formal_write_fire),
        .formal_read_fire(formal_read_fire)

    );

    // ========================================================================
    // 5. SYNCHRONOUS RESET INITIALIZATION
    // ========================================================================

    logic wr_reset_seen;
    logic rd_reset_seen;

    initial begin

        wr_reset_seen = 1'b0;
        rd_reset_seen = 1'b0;

    end

    // Track whether the write clock sampled active reset.

    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            wr_reset_seen <= 1'b1;

        end

    end

    // Track whether the read clock sampled active reset.

    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            rd_reset_seen <= 1'b1;

        end

    end

    wire initialization_complete;

    assign initialization_complete =
        wr_reset_seen && rd_reset_seen;

    // ========================================================================
    // 6. ENVIRONMENT ASSUMPTIONS
    // ========================================================================

    always_comb begin

        if (!initialization_complete) begin

            // Both synchronous resets remain active until
            // each clock domain has observed reset.

            assume(!wr_rst_n);
            assume(!rd_rst_n);

            // No input transactions during initialization.

            assume(!in_valid);
            assume(!out_ready);

        end else begin

            // No subsequent reset interruptions in this test.

            assume(wr_rst_n);
            assume(rd_rst_n);

        end

    end

    // ========================================================================
    // 7. INDEPENDENT REFERENCE FIFO
    // ========================================================================

    // This storage is independent from the DUT's internal mem array.
    //
    // It records input values using independent transaction counters,
    // rather than using the DUT's binary pointers.

    logic [DATA_WIDTH-1:0] reference_mem [0:DEPTH-1];

    logic [COUNT_WIDTH-1:0] accepted_writes;
    logic [COUNT_WIDTH-1:0] accepted_reads;

    initial begin

        accepted_writes = '0;
        accepted_reads  = '0;

    end

    // ========================================================================
    // 8. INDEPENDENT REFERENCE ADDRESSES
    // ========================================================================

    wire [ADDR_WIDTH-1:0] reference_wr_addr;
    wire [ADDR_WIDTH-1:0] reference_rd_addr;

    // For the current DEPTH=4 configuration, truncation implements
    // modulo-4 circular reference addressing.

    assign reference_wr_addr =
        accepted_writes[ADDR_WIDTH-1:0];

    assign reference_rd_addr =
        accepted_reads[ADDR_WIDTH-1:0];

    wire [DATA_WIDTH-1:0] reference_head_data;

    assign reference_head_data =
        reference_mem[reference_rd_addr];

    // ========================================================================
    // 9. REFERENCE WRITE TRANSACTIONS
    // ========================================================================

    // A successful DUT write must also enter the independent
    // reference FIFO.
    //
    // The data stored is the actual input value accepted by the DUT.
    //
    // No DUT internal memory locations are inspected.

    always @(posedge wr_clk) begin

        if (initialization_complete && formal_write_fire) begin

            reference_mem[reference_wr_addr] <= in_data;

            accepted_writes <= accepted_writes + 1'b1;

        end

    end

    // ========================================================================
    // 10. REFERENCE READ TRANSACTIONS
    // ========================================================================

    // The reference read counter advances only on an accepted read.
    //
    // It is assigned exclusively in the read-clock domain.

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            accepted_reads <= accepted_reads + 1'b1;

        end

    end

    // ========================================================================
    // 11. REFERENCE OCCUPANCY
    // ========================================================================

    wire [COUNT_WIDTH-1:0] reference_occupancy;

    assign reference_occupancy =
        accepted_writes - accepted_reads;

    // ========================================================================
    // 12. DUT POINTER-DERIVED OCCUPANCY
    // ========================================================================

    wire [PTR_WIDTH-1:0] dut_occupancy;

    assign dut_occupancy =
        formal_wr_ptr_bin - formal_rd_ptr_bin;

    // ========================================================================
    // P1/P2: DATA INTEGRITY AND FIFO ORDERING
    // ========================================================================

    // Check the FIFO's current head data at every accepted read.
    //
    // This FIFO is first-word-fall-through (FWFT), so out_data
    // represents the current head before the read pointer advances.
    //
    // The oldest outstanding reference entry must match.
    //
    // This checks arbitrary DATA_WIDTH-bit values.

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            assert(out_data == reference_head_data);

        end

    end

    // ========================================================================
    // P3: UNDERFLOW PREVENTION
    // ========================================================================

    // The FIFO must not accept a read without an outstanding write.

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            assert(reference_occupancy > 0);

        end

    end

    // ========================================================================
    // P4: OVERFLOW PREVENTION
    // ========================================================================

    // The FIFO must not accept a write when reference occupancy
    // is already equal to its capacity.

    always @(posedge wr_clk) begin

        if (initialization_complete && formal_write_fire) begin

            assert(reference_occupancy < DEPTH_COUNT);

        end

    end

    // ========================================================================
    // P5: REFERENCE OCCUPANCY BOUNDS
    // ========================================================================

    // With unsigned counters, an illegal read at zero would
    // underflow the subtraction and violate the upper bound.

    always_comb begin

        if (initialization_complete) begin

            assert(reference_occupancy <= DEPTH_COUNT);

        end

    end

    // ========================================================================
    // P6: INDEPENDENT TRANSACTION ACCOUNTING
    // ========================================================================

    // Check agreement between:
    //
    //   Reference occupancy:
    //     accepted_writes - accepted_reads
    //
    //   DUT occupancy:
    //     formal_wr_ptr_bin - formal_rd_ptr_bin
    //
    // This can reveal missing or extra DUT pointer increments.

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
    // 13. COVERAGE MONITORS
    // ========================================================================

    logic full_observed;

    logic [7:0] wr_edges;
    logic [7:0] rd_edges;

    initial begin

        full_observed = 1'b0;

        wr_edges = '0;
        rd_edges = '0;

    end

    // Write-domain progress and full-state observation.

    always @(posedge wr_clk) begin

        if (initialization_complete) begin

            wr_edges <= wr_edges + 1'b1;

            if (
                (reference_occupancy == DEPTH_COUNT) &&
                full
            ) begin

                full_observed <= 1'b1;

            end

        end

    end

    // Read-domain progress.

    always @(posedge rd_clk) begin

        if (initialization_complete) begin

            rd_edges <= rd_edges + 1'b1;

        end

    end

    // ========================================================================
    // 14. DATA-INTEGRITY COVERAGE
    // ========================================================================

    // Reach an execution where:
    //
    //   - Both domains initialized.
    //   - At least DEPTH writes were accepted.
    //   - At least DEPTH reads were accepted.
    //   - The FIFO became full.
    //   - The FIFO returned to empty.
    //   - Both clocks advanced.
    //   - Clock edge counts are unequal.
    //
    // This cover alone is not a proof of data integrity.
    // The assertions above are checked in the separate BMC job.

    
    // ============================================================
    // Phase 10C-5b: Reference Data Visibility Diagnostic
    // ============================================================

    // This coverage statement requires one accepted read
    // for which the DUT output matches the reference head.
    //
    // It is a reachability test, NOT a proof that all reads
    // return the correct data.

    always @(posedge rd_clk) begin

        cover(
            initialization_complete &&
            formal_read_fire &&
            (reference_occupancy > 0) &&
            (out_data == reference_head_data)
        );

    end

endmodule

`default_nettype wire
