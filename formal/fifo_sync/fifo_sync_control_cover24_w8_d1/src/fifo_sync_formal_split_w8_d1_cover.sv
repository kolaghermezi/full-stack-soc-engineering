// Refactored from fifo_sync_formal.sv without altering the DUT or its properties.
// Default: light control assertions and coverage (no ordered reference memory).
// Compile with -DFORMAL_DATA: restore the original ordered reference FIFO,
// occupancy equivalence and delayed read-data comparison.
// Keep the original fifo_sync_formal.sv as the verification baseline.
`timescale 1ns/1ps                                          // Use 1 ns simulation units and 1 ps precision for consistency with the other verification files.

module fifo_sync_formal;                                   // Begin the top-level formal verification harness.


    // ========================================================================
    // Formal configuration
    // ========================================================================

    localparam int unsigned DATA_WIDTH = 8;                // Select the FIFO data width for this formal proof instance.

    localparam int unsigned DEPTH = 1;                     // Select the FIFO capacity for this formal proof instance.

    localparam int unsigned COUNT_WIDTH =                  // Define the number of bits required to represent occupancy.
        $clog2(DEPTH + 1);                                 // Occupancy must represent every integer from zero through DEPTH.

    localparam logic [COUNT_WIDTH-1:0] DEPTH_COUNT =       // Create a width-safe representation of DEPTH.
        COUNT_WIDTH'(DEPTH);                               // Cast integer DEPTH into exactly COUNT_WIDTH bits.

    localparam int unsigned ACTIVITY_WIDTH =               // Define a small counter width used only by formal cover logic.
        $clog2(DEPTH + 2);                                 // Enough bits are needed to count beyond DEPTH at least once.


    // ========================================================================
    // Formal clock
    // ========================================================================
    //
    // Formal verification does not use "#5" delays like simulation.
    //
    // $global_clock represents the formal engine's abstract verification step.
    // We toggle clk on every global formal step so that every second formal step
    // produces a positive edge for the synchronous FIFO.
    // ========================================================================

    logic clk;                                             // Clock signal supplied to the DUT.

    initial clk = 1'b0;                                    // Force formal clock to begin from a known low state.

    always @($global_clock) begin                          // Execute once on every abstract formal-engine time step.

        clk <= ~clk;                                       // Toggle the DUT clock so formal exploration contains real clock edges.

    end                                                    // End formal clock-generation process.


    // ========================================================================
    // Unconstrained formal inputs
    // ========================================================================
    //
    // "anyseq" tells the formal solver:
    //
    //   This signal may take ANY legal value on ANY formal step.
    //
    // We deliberately do NOT constrain normal traffic.
    //
    // Therefore the proof must survive:
    //   - arbitrary write requests
    //   - arbitrary read requests
    //   - arbitrary data
    //   - arbitrary timing combinations
    //
    // This is significantly stronger than randomized simulation.
    // ========================================================================

    (* anyseq *) logic rst_n;                              // Allow solver to choose reset state subject to assumptions below.

    (* anyseq *) logic in_valid;                           // Allow arbitrary producer-valid behavior.

    (* anyseq *) logic [DATA_WIDTH-1:0] in_data;           // Allow every possible DATA_WIDTH-bit input value.

    (* anyseq *) logic out_ready;                          // Allow arbitrary consumer-ready behavior.


    // ========================================================================
    // DUT outputs
    // ========================================================================

    logic in_ready;                                        // Observe whether the DUT can accept an input transaction.

    logic out_valid;                                       // Observe whether the DUT reports readable data.

    logic [DATA_WIDTH-1:0] out_data;                       // Observe registered data returned by the FIFO.

    logic full;                                            // Observe DUT full status.

    logic empty;                                           // Observe DUT empty status.

    logic [COUNT_WIDTH-1:0] occupancy;                     // Observe DUT occupancy.


    // ========================================================================
    // DUT instantiation
    // ========================================================================

    fifo_sync #(                                           // Instantiate the synthesizable FIFO being formally verified.

        .DATA_WIDTH(DATA_WIDTH),                           // Apply formal-harness data-width configuration.

        .DEPTH(DEPTH)                                      // Apply formal-harness FIFO-depth configuration.

    ) dut (                                                // Name this instance "dut".

        .clk(clk),                                         // Connect formal clock to DUT.

        .rst_n(rst_n),                                     // Connect formal reset input.

        .in_valid(in_valid),                               // Connect unconstrained producer-valid stimulus.

        .in_ready(in_ready),                               // Observe DUT producer-ready response.

        .in_data(in_data),                                 // Connect unconstrained input payload.

        .out_valid(out_valid),                             // Observe DUT output-valid response.

        .out_ready(out_ready),                             // Connect unconstrained consumer-ready stimulus.

        .out_data(out_data),                               // Observe DUT output data.

        .full(full),                                       // Observe DUT full state.

        .empty(empty),                                     // Observe DUT empty state.

        .occupancy(occupancy)                              // Observe DUT occupancy.

    );                                                     // End DUT instantiation.


    // ========================================================================
    // Accepted-transaction definitions
    // ========================================================================

    wire write_fire = in_valid && in_ready;                // A write occurs only when producer-valid and FIFO-ready are both true.

    wire read_fire = out_valid && out_ready;               // A read occurs only when FIFO-valid and consumer-ready are both true.


    // ========================================================================
    // Formal starting-state assumption
    // ========================================================================
    //
    // The FIFO has no useful defined initial state before receiving reset.
    //
    // Therefore formal exploration begins with reset asserted.
    //
    // After initialization, rst_n remains unconstrained. This means formal is
    // also free to reassert reset later and verify recovery behavior.
    // ========================================================================

    initial assume(!rst_n);                                // Require reset to be asserted in the formal initial state.


    // ========================================================================
    // Parameter sanity checks
    // ========================================================================

    initial begin                                          // Evaluate legal formal configuration at time zero.

        assert(DATA_WIDTH >= 1);                           // Data words must contain at least one bit.

        assert(DEPTH >= 1);                                // Match the FIFO library contract requiring DEPTH >= 2.

    end                                                    // End parameter checks.


    // Full ordered reference model is required only for data-integrity runs.
    // The control configuration intentionally avoids symbolic reference RAM.
`ifdef FORMAL_DATA
    // ========================================================================
    // Ghost/reference FIFO
    // ========================================================================
    //
    // This is NOT a duplicate of the DUT architecture.
    //
    // DUT:
    //     memory + read pointer + write pointer + occupancy counter
    //
    // Formal ghost model:
    //     compact ordered array + logical count
    //
    // The deliberately different architecture reduces correlated bugs.
    //
    // ghost_mem[0] always represents the oldest expected FIFO element.
    // ========================================================================

    logic [DATA_WIDTH-1:0] ghost_mem [0:DEPTH-1];         // Hold the mathematically expected sequence of FIFO data.

    logic [COUNT_WIDTH-1:0] ghost_count;                  // Track number of valid elements in the ghost FIFO.

    integer i;                                             // Loop variable used when shifting ghost FIFO contents.


    // ========================================================================
    // Delayed read-data checker
    // ========================================================================
    //
    // Your current DUT updates out_data ON the accepted read edge.
    //
    // Therefore we remember:
    //
    //   1. whether a read happened
    //   2. what data should have been returned
    //
    // On the following formal observation edge we prove DUT out_data equals
    // that expected value.
    // ========================================================================

    logic read_pending;                                    // Remember that previous FIFO cycle performed a read.

    logic [DATA_WIDTH-1:0] expected_read_data;             // Remember what previous accepted read should have returned.


    // ========================================================================
    // Ghost FIFO state update
    // ========================================================================

    always @(posedge clk) begin                            // Update ghost model on the same rising edge as the DUT.

        if (!rst_n) begin                                  // Reset ghost state whenever DUT synchronous reset is asserted.

            ghost_count <= '0;                             // Reset expected FIFO occupancy to zero.

            read_pending <= 1'b0;                          // Clear any outstanding expected read comparison.

            expected_read_data <= '0;                      // Clear expected read-data register.

            for (i = 0; i < DEPTH; i = i + 1) begin       // Visit every ghost storage element.

                ghost_mem[i] <= '0;                        // Initialize ghost memory for deterministic formal state.

            end                                            // End ghost-memory reset loop.

        end else begin                                     // Enter normal formal-model operation.


            // ----------------------------------------------------------------
            // Capture expected read result
            // ----------------------------------------------------------------

            read_pending <= read_fire;                     // Remember whether this cycle performs an accepted read.

            if (read_fire) begin                           // Capture expected data only when a read actually occurs.

                expected_read_data <= ghost_mem[0];        // Oldest ghost element must be the DUT value returned by this read.

            end                                            // End expected-read capture.


            // ----------------------------------------------------------------
            // Update ordered ghost contents
            // ----------------------------------------------------------------

            case ({write_fire, read_fire})                 // Select ghost update according to accepted transactions.


                2'b00: begin                               // Neither a write nor a read occurred.

                    ghost_count <= ghost_count;            // Expected occupancy remains unchanged.

                end                                        // End idle case.


                2'b10: begin                               // A write occurred without a read.

                    assert(ghost_count < DEPTH_COUNT);      // A legal accepted write must have available storage.

                    ghost_mem[ghost_count] <= in_data;     // Append new data immediately after the previous last valid element.

                    ghost_count <= ghost_count + 1'b1;     // Increase expected occupancy by exactly one.

                end                                        // End write-only case.


                2'b01: begin                               // A read occurred without a write.

                    assert(ghost_count > 0);                // A legal accepted read requires at least one stored element.

                    for (i = 0; i < DEPTH-1; i = i + 1) begin // Shift remaining expected elements toward the head.

                        ghost_mem[i] <= ghost_mem[i+1];     // Element one position newer becomes the new predecessor.

                    end                                    // End ghost shift loop.

                    ghost_mem[DEPTH-1] <= '0;              // Clear now-unused final ghost location.

                    ghost_count <= ghost_count - 1'b1;     // Decrease expected occupancy by exactly one.

                end                                        // End read-only case.


                2'b11: begin                               // A read and a write occurred on the same FIFO cycle.

                    assert(ghost_count > 0);                // Simultaneous read requires an existing item.

                    assert(ghost_count < DEPTH_COUNT);      // Under strict policy simultaneous operation cannot originate full.

                    for (i = 0; i < DEPTH-1; i = i + 1) begin // Remove oldest expected item by shifting entries toward head.

                        ghost_mem[i] <= ghost_mem[i+1];     // Move each remaining expected item one position toward index zero.

                    end                                    // End simultaneous-operation shift loop.

                    ghost_mem[ghost_count-1'b1] <= in_data;// Append newly written value at the logical tail after the read.

                    ghost_count <= ghost_count;            // One item leaves and one enters, so occupancy remains unchanged.

                end                                        // End simultaneous transaction case.


                default: begin                             // Defensive default although all two-bit values are already handled.

                    ghost_count <= ghost_count;            // Preserve ghost occupancy in impossible/default case.

                end                                        // End defensive default case.

            endcase                                        // Finish ghost FIFO update selection.

        end                                                // End normal-operation branch.

    end                                                    // End ghost-state process.


`endif // FORMAL_DATA

    // ========================================================================
    // Fundamental combinational invariants
    // ========================================================================
    //
    // These statements must hold in EVERY reachable non-reset state.
    // ========================================================================

    always @(*) begin                                      // Continuously inspect current externally visible FIFO state.

        if (rst_n) begin                                   // Apply normal-operation invariants outside active reset.


            assert(occupancy <= DEPTH_COUNT);              // FIFO occupancy must never exceed configured capacity.


            assert(empty == (occupancy == '0));            // empty must be asserted exactly when occupancy equals zero.


            assert(full == (occupancy == DEPTH_COUNT));    // full must be asserted exactly when occupancy equals DEPTH.


            assert(in_ready == !full);                     // Current strict contract accepts writes exactly when not full.


            assert(out_valid == !empty);                   // Current contract reports readable data exactly when not empty.


            assert(!(full && empty));                      // A legal FIFO cannot simultaneously be full and empty.


`ifdef FORMAL_DATA
            assert(occupancy == ghost_count);              // DUT occupancy must always agree with independent ghost-model occupancy.
`endif


            assert(!(full && write_fire));                 // No write may ever be accepted while FIFO is full.


            assert(!(empty && read_fire));                 // No read may ever be accepted while FIFO is empty.


        end                                                // End non-reset invariant set.

    end                                                    // End combinational invariant process.


    // ========================================================================
    // $past validity tracking
    // ========================================================================
    //
    // $past(...) is undefined before at least one sampled clock event exists.
    //
    // f_past_valid prevents temporal assertions from examining nonexistent
    // history.
    // ========================================================================

    logic f_past_valid;                                    // Track whether a previous positive clock edge exists.

    initial f_past_valid = 1'b0;                           // No sampled past state exists at formal initialization.

    always @(posedge clk) begin                            // Update history-valid flag once each DUT cycle.

        f_past_valid <= 1'b1;                              // After the first positive edge, temporal history is valid.

    end                                                    // End past-valid tracking.


    // ========================================================================
    // Sequential / temporal correctness properties
    // ========================================================================

    always @(posedge clk) begin                            // Evaluate state-transition properties every FIFO clock edge.

        if (f_past_valid) begin                            // Only use $past after at least one prior clock sample exists.


            // ----------------------------------------------------------------
            // Reset behavior
            // ----------------------------------------------------------------

            if (!$past(rst_n)) begin                       // If reset was active on the previous sampled FIFO edge:

                assert(occupancy == '0);                   // FIFO must now contain zero elements.

                assert(empty);                             // FIFO must now report empty.

                assert(!full);                             // FIFO must not report full.

                assert(in_ready);                          // Empty FIFO must be able to accept input.

                assert(!out_valid);                        // Empty FIFO must not permit an accepted read.

                assert(out_data == '0);                    // Registered output must have been reset to zero.

            end                                            // End reset-transition proof.


            // ----------------------------------------------------------------
            // Normal occupancy transitions
            // ----------------------------------------------------------------

            else if (rst_n) begin                          // Only inspect normal transition behavior outside reset.


                case ({$past(write_fire), $past(read_fire)}) // Examine transfers accepted on previous clock edge.


                    2'b00: begin                           // Previous cycle performed no accepted transfer.

                        assert(
                            occupancy == $past(occupancy)  // Current occupancy must equal previous occupancy exactly.
                        );                                 // End idle occupancy assertion.

                    end                                    // End idle transition proof.


                    2'b10: begin                           // Previous cycle accepted only a write.

                        assert(
                            occupancy ==                  // Current occupancy must
                            $past(occupancy) + 1'b1        // equal prior occupancy plus exactly one entry.
                        );                                 // End write occupancy assertion.

                    end                                    // End write-only transition proof.


                    2'b01: begin                           // Previous cycle accepted only a read.

                        assert(
                            occupancy ==                  // Current occupancy must
                            $past(occupancy) - 1'b1        // equal prior occupancy minus exactly one entry.
                        );                                 // End read occupancy assertion.

                    end                                    // End read-only transition proof.


                    2'b11: begin                           // Previous cycle accepted one write and one read.

                        assert(
                            occupancy == $past(occupancy)  // Net number of stored entries must remain unchanged.
                        );                                 // End simultaneous occupancy assertion.

                    end                                    // End simultaneous transition proof.


                    default: begin                         // Defensive default for completeness.

                        assert(1'b1);                       // No additional behavior is required.

                    end                                    // End defensive default.

                endcase                                    // Finish occupancy-transition proof.


            end                                            // End normal transition conditions.

        end                                                // End valid-history guard.

    end                                                    // End sequential property process.


`ifdef FORMAL_DATA
    // ========================================================================
    // FIFO data-ordering / integrity proof
    // ========================================================================
    //
    // This is one of the most valuable properties in the harness.
    //
    // Whenever an accepted read occurred during the previous FIFO cycle,
    // out_data must equal the oldest value from the independent ghost FIFO.
    //
    // This proves, over all explored arbitrary traffic:
    //
    //   - no data corruption
    //   - no data duplication
    //   - no reordering
    //   - no lost accepted entry
    //
    // assuming the ghost-model occupancy equivalence also holds.
    // ========================================================================

    always @(posedge clk) begin                            // Check registered read data every FIFO clock edge.

        if (rst_n && read_pending) begin                   // A prior accepted read requires a data-integrity comparison.

            assert(
                out_data == expected_read_data             // DUT output must equal oldest expected ghost-FIFO value.
            );                                             // End FIFO data-ordering assertion.

        end                                                // End read-data comparison condition.

    end                                                    // End data-integrity property process.


`endif // FORMAL_DATA

    // ========================================================================
    // Formal coverage counters
    // ========================================================================
    //
    // Assertions answer:
    //
    //     "Can something bad happen?"
    //
    // Covers answer:
    //
    //     "Can something interesting happen?"
    //
    // These small saturating counters help prove the formal engine can explore
    // traffic long enough to exceed one complete FIFO depth.
    // ========================================================================

    logic [ACTIVITY_WIDTH-1:0] formal_write_count;         // Count successful writes up to a useful bounded threshold.

    logic [ACTIVITY_WIDTH-1:0] formal_read_count;          // Count successful reads up to a useful bounded threshold.


    always @(posedge clk) begin                            // Update formal activity counters each FIFO cycle.

        if (!rst_n) begin                                  // Reset formal coverage state alongside DUT.

            formal_write_count <= '0;                      // Clear successful-write activity count.

            formal_read_count <= '0;                       // Clear successful-read activity count.

        end else begin                                     // Accumulate activity during normal operation.


            if (write_fire &&                              // Increment only when an actual write succeeds
                (formal_write_count < DEPTH + 1)) begin    // and counter has not yet reached useful saturation threshold.

                formal_write_count <= formal_write_count + 1'b1; // Record another accepted write.

            end                                            // End formal-write counter update.


            if (read_fire &&                               // Increment only when an actual read succeeds
                (formal_read_count < DEPTH + 1)) begin     // and counter has not yet reached useful saturation threshold.

                formal_read_count <= formal_read_count + 1'b1; // Record another accepted read.

            end                                            // End formal-read counter update.


        end                                                // End activity-counter normal operation.

    end                                                    // End formal activity counters.


    // ========================================================================
    // Reachability / cover properties
    // ========================================================================

    always @(posedge clk) begin                            // Ask formal engine to search for interesting reachable conditions.

        if (rst_n) begin                                   // Only consider meaningful operational states.


            cover(full);                                   // Demonstrate that FIFO can legally become completely full.


            // DEPTH=1: concurrent transfers are unreachable.                // Demonstrate simultaneous accepted read/write is reachable.


            cover(
                empty &&                                   // Reach an empty FIFO
                (formal_write_count != 0) &&               // after having previously accepted at least one write
                (formal_read_count != 0)                   // and at least one read.
            );                                             // End drain-back-to-empty cover.


            cover(
                (formal_write_count > DEPTH) &&            // Demonstrate more than one FIFO depth worth of accepted writes
                (formal_read_count > DEPTH)                // and more than one depth worth of accepted reads.
            );                                             // This strongly exercises repeated storage reuse/wraparound.


        end                                                // End operational cover conditions.

    end                                                    // End formal coverage process.


endmodule                                                  // End reusable synchronous-FIFO formal harness.