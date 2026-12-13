// ***************************************************************************
// FILE_NAME: fifo_async_cdc_symbolic_data_formal.sv
// ****************************************************************************

`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-5c
// Symbolic Transaction Tracking for Independent-Clock Asynchronous FIFO
//
// Configuration:
//   DATA_WIDTH = 8
//   DEPTH      = 4
//
// Objectives:
//
//   P1: Capture the data of one arbitrary accepted write transaction.
//
//   P2: Track accepted write/read transaction ordinals independently
//       of the DUT binary and Gray pointer values.
//
//   P3: When the selected transaction is read, check that the
//       output matches its originally captured input.
//
//   P4: Detect reads without outstanding accepted writes.
//
//   P5: Detect writes when no physical storage capacity remains.
//
//   P6: Cover a selected write followed by its corresponding read.
//
// Verification scope:
//   Bounded multiclock RTL functional verification.
//
// Restrictions:
//   - Power-of-two FIFO DEPTH, as required by the DUT design.
//   - No reset after both domains finish initialization.
//   - COUNT_WIDTH must accommodate the BMC transaction horizon.
//   - Physical metastability is not modeled.
// ============================================================================

module fifo_async_cdc_wrap_formal #(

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
    // 1. PARAMETERS
    // ========================================================================

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);
    localparam int unsigned PTR_WIDTH  = ADDR_WIDTH + 1;

    // Six bits accommodate transaction counts 0 through 63.
    //
    // Suitable for the planned BMC horizons below 64 steps.
    // Revisit this width before substantially deeper analysis.

    localparam int unsigned COUNT_WIDTH = 6;

    localparam logic [COUNT_WIDTH-1:0] DEPTH_COUNT = DEPTH;

    // ========================================================================
    // 2. DUT INTERFACE
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // Formal DUT observations.

    wire [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;

    wire formal_write_fire;
    wire formal_read_fire;

    // ========================================================================
    // 3. DUT INSTANTIATION
    // ========================================================================

    fifo_async #(

        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)

    ) dut (

        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_rd_ptr_bin(formal_rd_ptr_bin),

        .formal_write_fire(formal_write_fire),
        .formal_read_fire(formal_read_fire)

    );

    // ========================================================================
    // 4. RESET INITIALIZATION
    // ========================================================================

    logic wr_reset_seen;
    logic rd_reset_seen;

    initial begin

        wr_reset_seen = 1'b0;
        rd_reset_seen = 1'b0;

    end

    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            wr_reset_seen <= 1'b1;

        end

    end

    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            rd_reset_seen <= 1'b1;

        end

    end

    wire initialization_complete;

    assign initialization_complete =
        wr_reset_seen && rd_reset_seen;

    // ========================================================================
    // 5. FORMAL ENVIRONMENT ASSUMPTIONS
    // ========================================================================

    // During initialization:
    //   - Both synchronous resets remain active.
    //   - No input or output handshake is permitted.
    //
    // After initialization:
    //   - Both resets remain deasserted.
    //
    // This models the same reset protocol used by our earlier
    // occupancy and data-integrity harnesses.

    always_comb begin

        if (!initialization_complete) begin

            assume(!wr_rst_n);
            assume(!rd_rst_n);

            assume(!in_valid);
            assume(!out_ready);

        end else begin

            assume(wr_rst_n);
            assume(rd_rst_n);

        end

    end

    // ========================================================================
    // 6. INDEPENDENT TRANSACTION COUNTERS
    // ========================================================================

    // These counters track accepted transactions.
    //
    // They are NOT derived from:
    //   - DUT write pointer
    //   - DUT read pointer
    //   - Gray-coded pointers
    //   - Synchronizer outputs

    logic [COUNT_WIDTH-1:0] accepted_writes;
    logic [COUNT_WIDTH-1:0] accepted_reads;

    initial begin

        accepted_writes = '0;
        accepted_reads  = '0;

    end

    // ========================================================================
    // 7. ARBITRARY TRANSACTION SELECTION
    // ========================================================================

    // selected_index is chosen symbolically by the formal solver.
    //
    // (* anyconst *) means the value is constant throughout
    // an execution but otherwise unconstrained.
    //
    // Transaction numbering starts at zero.
    //
    // For example:
    //
    //   selected_index = 0 -> first accepted write/read
    //   selected_index = 1 -> second accepted write/read
    //   selected_index = 4 -> fifth accepted write/read
    //
    // Do not assume selected_index == 0 in the BMC test.
    // Its arbitrary value is essential to the verification method.

    (* anyconst *)
    logic [COUNT_WIDTH-1:0] selected_index;

    // ========================================================================
    // 8. SYMBOLIC DATA CAPTURE STATE
    // ========================================================================

    // Only one reference data item is stored.
    //
    // There is no duplicated reference FIFO memory.

    logic [DATA_WIDTH-1:0] captured_data;

    logic selected_write_seen;

    initial begin

        selected_write_seen = 1'b0;

    end

    // ========================================================================
    // 9. SELECTED TRANSACTION DETECTION
    // ========================================================================

    wire selected_write_fire;
    wire selected_read_fire;

    assign selected_write_fire =
        initialization_complete &&
        formal_write_fire &&
        (accepted_writes == selected_index);

    assign selected_read_fire =
        initialization_complete &&
        formal_read_fire &&
        (accepted_reads == selected_index);

    // ========================================================================
    // 10. WRITE-DOMAIN REFERENCE UPDATE
    // ========================================================================

    // accepted_writes increments on every successful write.
    //
    // When the accepted-write ordinal matches selected_index,
    // capture the data presented to the DUT.
    //
    // The capture remains valid for the rest of this run.
    //
    // No reset occurs after initialization in this model.

    always @(posedge wr_clk) begin

        if (initialization_complete) begin

            if (formal_write_fire) begin

                accepted_writes <= accepted_writes + 1'b1;

                if (accepted_writes == selected_index) begin

                    captured_data <= in_data;

                    selected_write_seen <= 1'b1;

                end

            end

        end

    end

    // ========================================================================
    // 11. READ-DOMAIN REFERENCE UPDATE
    // ========================================================================

    // accepted_reads increments only on a successful read.
    //
    // The read counter is not assigned in the write domain.

    always @(posedge rd_clk) begin

        if (initialization_complete) begin

            if (formal_read_fire) begin

                accepted_reads <= accepted_reads + 1'b1;

            end

        end

    end

    // ========================================================================
    // 12. INDEPENDENT REFERENCE OCCUPANCY
    // ========================================================================

    wire [COUNT_WIDTH-1:0] reference_occupancy;

    assign reference_occupancy =
        accepted_writes - accepted_reads;

    // DUT pointer-derived occupancy is used only for comparison
    // and diagnostic visibility.
    //
    // It does not determine selected_index or captured_data.

    wire [PTR_WIDTH-1:0] dut_occupancy;

    assign dut_occupancy =
        formal_wr_ptr_bin - formal_rd_ptr_bin;

    // ========================================================================
    // P1/P2/P3: SELECTED TRANSACTION DATA INTEGRITY
    // ========================================================================

    // At the read-clock edge that consumes selected transaction k:
    //
    //   1. Its accepted write must already have been observed.
    //
    //   2. The output data must equal the captured input data.
    //
    // For a FWFT FIFO, output data is inspected before
    // the read pointer advances.
    //
    // The verification checks one arbitrary ordinal k.
    //
    // With selected_index unconstrained, BMC must consider any
    // selected ordinal that can be reached within the bound.

    always @(posedge rd_clk) begin

        if (selected_read_fire) begin

            assert(selected_write_seen);

            assert(out_data == captured_data);

        end

    end

    // ========================================================================
    // P4: NO ACCEPTED READ WITHOUT AN OUTSTANDING WRITE
    // ========================================================================

    always @(posedge rd_clk) begin

        if (initialization_complete && formal_read_fire) begin

            assert(accepted_reads < accepted_writes);

        end

    end

    // ========================================================================
    // P5: NO ACCEPTED WRITE AT FULL PHYSICAL OCCUPANCY
    // ========================================================================

    always @(posedge wr_clk) begin

        if (initialization_complete && formal_write_fire) begin

            assert(reference_occupancy < DEPTH_COUNT);

        end

    end

    // ========================================================================
    // P6: TRANSACTION OCCUPANCY BOUNDS
    // ========================================================================

    always_comb begin

        if (initialization_complete) begin

            assert(reference_occupancy <= DEPTH_COUNT);

        end

    end

    // ========================================================================
    // P7: DUT POINTER OCCUPANCY CONSISTENCY
    // ========================================================================

    always_comb begin

        if (initialization_complete) begin

            assert(
                dut_occupancy ==
                reference_occupancy[PTR_WIDTH-1:0]
            );

        end

    end

    // ========================================================================
    // P8: HANDSHAKE CONSISTENCY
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
    // 13. COVERAGE: SELECTED WRITE FOLLOWED BY SELECTED READ
    // ========================================================================

    // This establishes that a chosen transaction can:
    //
    //   - Enter the FIFO.
    //   - Remain outstanding.
    //   - Reach the output.
    //   - Be accepted by the read domain.
    //
    // The covered transaction is chosen by selected_index.
    //
    // This does not replace the assertion-based BMC test.

    
    // ========================================================================
    // PHASE 10C-6
    // WRAPAROUND AND SELECTED-TRANSACTION COVERAGE
    // ========================================================================

    // The SBY configuration selects one of two targets:
    //
    // FIFO_WRAP_FULL undefined:
    //   selected_index = DEPTH
    //   Fifth write for DEPTH=4
    //   Verifies reachability after memory-address reuse.
    //
    // FIFO_WRAP_FULL defined:
    //   selected_index = 2*DEPTH
    //   Ninth write for DEPTH=4
    //   Verifies reachability after full binary-pointer rollover.
    //
    // selected_index remains an unconstrained anyconst
    // in the underlying formal harness.
    //
    // Equality with TARGET_INDEX is imposed only by the
    // cover target, not by an environment assumption.

`ifdef FIFO_WRAP_FULL

    localparam logic [COUNT_WIDTH-1:0] TARGET_INDEX =
        2 * DEPTH;

`else

    localparam logic [COUNT_WIDTH-1:0] TARGET_INDEX =
        DEPTH;

`endif

    // ------------------------------------------------------------------------
    // Derived diagnostic signals
    // ------------------------------------------------------------------------

    wire target_selected;

    assign target_selected =
        (selected_index == TARGET_INDEX);

    // This is the physical memory address associated with
    // the selected transaction ordinal.
    //
    // For DEPTH=4:
    //
    // TARGET_INDEX=4 -> address 0
    // TARGET_INDEX=8 -> address 0
    //
    // Address reuse by itself is not sufficient to prove
    // data integrity; the selected read must also be reached.

    wire [ADDR_WIDTH-1:0] target_memory_addr;

    assign target_memory_addr =
        TARGET_INDEX[ADDR_WIDTH-1:0];

    // ------------------------------------------------------------------------
    // Coverage: selected transaction survives wraparound
    // ------------------------------------------------------------------------

    // At the selected read:
    //
    // 1. The requested transaction index must be selected.
    // 2. Its corresponding write must have been accepted.
    // 3. The selected input value must have been captured.
    // 4. An outstanding item must exist.
    // 5. The read ordinal must match the selected transaction.
    // 6. The DUT output must match the captured value.
    //
    // This tests reachability of a matching read, not an
    // exhaustive proof of data integrity after wraparound.

    always @(posedge rd_clk) begin

        cover(

            initialization_complete &&

            target_selected &&

            selected_write_seen &&

            selected_read_fire &&

            (accepted_writes > TARGET_INDEX) &&

            (accepted_reads == TARGET_INDEX) &&

            (reference_occupancy > 0) &&

            (out_data == captured_data)

        );

    end

endmodule

`default_nettype wire
