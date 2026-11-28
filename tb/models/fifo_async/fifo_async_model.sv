`timescale 1ns/1ps                                              // Use 1 ns simulation units and 1 ps precision, matching the FIFO testbench.

`default_nettype none                                           // Disable accidental implicit wire creation caused by misspelled signal names.


module fifo_async_model #(                                      // Begin declaration of the asynchronous FIFO behavioral reference model.

    parameter int unsigned DATA_WIDTH = 32,                     // Define width of each logical FIFO data element.

    parameter int unsigned DEPTH      = 16                      // Define maximum logical FIFO capacity used for model sanity checking.

)(                                                              // Begin module port declaration.


    // ========================================================================
    // Write-domain observation interface
    // ========================================================================

    input logic                  wr_clk,                         // Observe the DUT write-domain clock.

    input logic                  wr_rst_n,                       // Observe the DUT write-domain synchronous active-low reset.

    input logic                  in_valid,                       // Observe producer write-request validity.

    input logic                  in_ready,                       // Observe whether the DUT actually permits the requested write.

    input logic [DATA_WIDTH-1:0] in_data,                        // Observe data presented to the DUT during an accepted write.


    // ========================================================================
    // Read-domain observation interface
    // ========================================================================

    input logic                  rd_clk,                         // Observe the independent DUT read-domain clock.

    input logic                  rd_rst_n,                       // Observe the DUT read-domain synchronous active-low reset.

    input logic                  out_valid,                      // Observe whether the DUT claims out_data contains a valid FIFO element.

    input logic                  out_ready,                      // Observe whether the consumer is accepting the current FIFO element.

    input logic [DATA_WIDTH-1:0] out_data,                       // Observe the actual FWFT value presented by the DUT.


    // ========================================================================
    // Model visibility / statistics outputs
    // ========================================================================

    output int unsigned model_count,                            // Report instantaneous logical number of entries held by the model.

    output logic        model_logical_empty,                    // Indicate whether the abstract model currently contains zero entries.

    output logic        model_logical_full,                     // Indicate whether the abstract model currently contains DEPTH entries.

    output longint unsigned accepted_writes,                    // Count all writes successfully accepted by the DUT.

    output longint unsigned accepted_reads,                     // Count all reads successfully accepted by the DUT.

    output longint unsigned blocked_writes,                     // Count write requests rejected because DUT deasserted in_ready.

    output longint unsigned blocked_reads,                      // Count read requests rejected because DUT deasserted out_valid.

    output longint unsigned simultaneous_transfers,             // Count timestamps at which both clock domains accept transactions.

    output longint unsigned data_mismatches,                    // Count FIFO data-ordering/integrity mismatches detected by the scoreboard.

    output logic [DATA_WIDTH-1:0] last_expected_read,            // Preserve most recently expected FIFO read value for debugging.

    output logic [DATA_WIDTH-1:0] last_actual_read,              // Preserve most recently observed DUT read value for debugging.

    output logic                  last_read_match                // Indicate whether the most recently accepted read matched the model.

);                                                              // End model port declaration.


    // ========================================================================
    // Abstract FIFO storage
    // ========================================================================
    //
    // This queue is intentionally NOT implemented like the DUT.
    //
    // DUT implementation:
    //
    //      binary pointers
    //      Gray pointers
    //      two-stage synchronizers
    //      shared RAM
    //      full/empty equations
    //
    // Reference implementation:
    //
    //      push_back()
    //      pop_front()
    //
    // The structural difference is intentional because duplicating the DUT
    // architecture could reproduce the same implementation bug in the model.
    // ========================================================================

    logic [DATA_WIDTH-1:0] model_queue[$];                       // Dynamic SystemVerilog queue storing accepted data in ideal FIFO order.


    // ========================================================================
    // Previous clock-state storage
    // ========================================================================
    //
    // A single behavioral process monitors BOTH clocks.
    //
    // This avoids having two separate always blocks modify the same dynamic
    // queue, which could create simulator scheduling races if wr_clk and rd_clk
    // rise during the same simulation time slot.
    //
    // We therefore remember each clock's previous value and explicitly detect
    // rising edges.
    // ========================================================================

    logic wr_clk_prev;                                         // Store previously observed write-clock level.

    logic rd_clk_prev;                                         // Store previously observed read-clock level.


    // ========================================================================
    // Edge-detection state
    // ========================================================================

    logic wr_rise;                                             // Indicate that the current event contains a write-clock rising edge.

    logic rd_rise;                                             // Indicate that the current event contains a read-clock rising edge.


    // ========================================================================
    // Transaction indicators
    // ========================================================================

    logic model_write_fire;                                    // Represent an accepted DUT write on a write-clock rising edge.

    logic model_read_fire;                                     // Represent an accepted DUT read on a read-clock rising edge.


    // ========================================================================
    // Temporary expected-read value
    // ========================================================================

    logic [DATA_WIDTH-1:0] expected_read;                       // Temporarily hold the oldest expected queue element during comparison.


    // ========================================================================
    // Parameter validation
    // ========================================================================

    initial begin                                              // Perform model configuration checks once at simulation startup.

        if (DATA_WIDTH < 1) begin                              // Reject an impossible zero-width payload configuration.

            $fatal(                                           // Immediately stop simulation for illegal model configuration.

                1,                                            // Return a nonzero simulator exit status.

                "fifo_async_model: DATA_WIDTH must be >= 1"    // Explain the configuration violation.

            );                                                // End fatal diagnostic.

        end                                                   // End DATA_WIDTH validation.


        if (DEPTH < 1) begin                                  // Require at least one logical FIFO entry.

            $fatal(                                           // Immediately stop simulation for illegal capacity.

                1,                                            // Return a nonzero simulator exit status.

                "fifo_async_model: DEPTH must be >= 1"         // Explain the configuration violation.

            );                                                // End fatal diagnostic.

        end                                                   // End DEPTH validation.

    end                                                       // End parameter-validation process.


    // ========================================================================
    // Initial behavioral-model state
    // ========================================================================

    initial begin                                              // Initialize all simulation-only verification state.

        wr_clk_prev = 1'b0;                                    // Assume the write clock begins low.

        rd_clk_prev = 1'b0;                                    // Assume the read clock begins low.


        wr_rise = 1'b0;                                        // Initialize write-edge detection inactive.

        rd_rise = 1'b0;                                        // Initialize read-edge detection inactive.


        model_write_fire = 1'b0;                               // Initialize accepted-write event indicator inactive.

        model_read_fire = 1'b0;                                // Initialize accepted-read event indicator inactive.


        model_queue.delete();                                  // Ensure the reference queue begins completely empty.

        model_count = 0;                                       // Initialize abstract occupancy to zero.

        model_logical_empty = 1'b1;                            // An empty model queue begins logically empty.

        model_logical_full = 1'b0;                             // An empty model queue cannot begin full.


        accepted_writes = 0;                                   // Clear accepted-write statistic.

        accepted_reads = 0;                                    // Clear accepted-read statistic.

        blocked_writes = 0;                                    // Clear blocked-write statistic.

        blocked_reads = 0;                                     // Clear blocked-read statistic.

        simultaneous_transfers = 0;                            // Clear simultaneous-transfer statistic.

        data_mismatches = 0;                                   // Clear scoreboard data-mismatch statistic.


        expected_read = '0;                                    // Initialize temporary expected-read storage.

        last_expected_read = '0;                               // Clear previous expected-read debug value.

        last_actual_read = '0;                                 // Clear previous DUT-read debug value.

        last_read_match = 1'b1;                                // Begin in a clean no-error comparison state.

    end                                                       // End initialization process.


    // ========================================================================
    // Centralized dual-clock behavioral monitor
    // ========================================================================
    //
    // This process wakes whenever EITHER clock changes state.
    //
    // It detects rising edges manually and updates the single reference queue
    // from one procedural context. This prevents multiple procedural blocks
    // from modifying the dynamic queue independently.
    // ========================================================================

    always @(wr_clk or rd_clk) begin                           // React whenever either observed clock changes level.


        // --------------------------------------------------------------------
        // Detect rising edges
        // --------------------------------------------------------------------

        wr_rise =                                               // Determine whether this event is a write-clock rising edge.

            (wr_clk_prev === 1'b0) &&                          // Previous write-clock level must have been low.

            (wr_clk      === 1'b1);                            // Current write-clock level must now be high.


        rd_rise =                                               // Determine whether this event is a read-clock rising edge.

            (rd_clk_prev === 1'b0) &&                          // Previous read-clock level must have been low.

            (rd_clk      === 1'b1);                            // Current read-clock level must now be high.


        // --------------------------------------------------------------------
        // Preserve current clock levels for next edge-detection event
        // --------------------------------------------------------------------

        wr_clk_prev = wr_clk;                                  // Save current write-clock state.

        rd_clk_prev = rd_clk;                                  // Save current read-clock state.


        // --------------------------------------------------------------------
        // Determine accepted DUT transactions
        // --------------------------------------------------------------------

        model_write_fire =                                     // Determine whether DUT accepts a write in this event.

            wr_rise &&                                         // Transaction must occur on write-domain rising edge.

            wr_rst_n &&                                        // Write domain must be out of reset.

            in_valid &&                                        // Producer must be presenting valid data.

            in_ready;                                          // DUT must permit the transfer.


        model_read_fire =                                      // Determine whether DUT accepts a read in this event.

            rd_rise &&                                         // Transaction must occur on read-domain rising edge.

            rd_rst_n &&                                        // Read domain must be out of reset.

            out_valid &&                                       // DUT must advertise a valid output element.

            out_ready;                                         // Consumer must accept the output element.


        // ====================================================================
        // Reset handling
        // ====================================================================
        //
        // The current FIFO contract does not preserve queue contents when one
        // clock domain is reset independently. Therefore any sampled local
        // reset invalidates the model's logical contents.
        // ====================================================================

        if (                                                   // Detect either clock domain sampling reset active.

            (wr_rise && !wr_rst_n) ||                          // Write domain sampled its reset.

            (rd_rise && !rd_rst_n)                             // Read domain sampled its reset.

        ) begin                                                // Begin model reset behavior.

            model_queue.delete();                              // Discard all previously modeled FIFO contents.

            model_count = 0;                                   // Reset abstract occupancy.

            model_logical_empty = 1'b1;                        // Reset logical model state to empty.

            model_logical_full = 1'b0;                         // Reset logical model state to not-full.


            accepted_writes = 0;                               // Restart accepted-write statistics.

            accepted_reads = 0;                                // Restart accepted-read statistics.

            blocked_writes = 0;                                // Restart blocked-write statistics.

            blocked_reads = 0;                                 // Restart blocked-read statistics.

            simultaneous_transfers = 0;                        // Restart simultaneous-transfer statistics.

            data_mismatches = 0;                               // Restart scoreboard-mismatch statistics.


            expected_read = '0;                                // Clear temporary expected-read state.

            last_expected_read = '0;                           // Clear previous expected-read debug information.

            last_actual_read = '0;                             // Clear previous DUT-read debug information.

            last_read_match = 1'b1;                            // Return most recent comparison state to passing.

        end else begin                                         // Enter normal model operation when no reset is being sampled.


            // =================================================================
            // Record blocked WRITE requests
            // =================================================================

            if (wr_rise && wr_rst_n && in_valid && !in_ready) begin // Detect producer request rejected by DUT backpressure.

                blocked_writes++;                              // Count one blocked write attempt.

            end                                                // End blocked-write accounting.


            // =================================================================
            // Record blocked READ requests
            // =================================================================

            if (rd_rise && rd_rst_n && out_ready && !out_valid) begin // Detect consumer request while DUT advertises no valid element.

                blocked_reads++;                               // Count one blocked read attempt.

            end                                                // End blocked-read accounting.


            // =================================================================
            // Process READ before WRITE
            // =================================================================
            //
            // If both clocks happen to rise in the same simulation timestep,
            // the old FIFO head is conceptually consumed before a simultaneously
            // accepted new write is appended.
            //
            // IMPORTANT:
            //
            // model_queue.pop_front() must occur EXACTLY ONCE for every legal
            // accepted read.
            // =================================================================

            if (model_read_fire) begin                         // Enter scoreboard logic for an accepted DUT read.


                if (model_queue.size() == 0) begin             // Detect DUT read with no corresponding accepted unread reference item.

                    data_mismatches++;                         // Count this impossible read as a behavioral failure.

                    last_actual_read = out_data;               // Preserve unexpected DUT data for debugging.

                    last_expected_read = 'x;                   // No legal expected value exists for a phantom read.

                    last_read_match = 1'b0;                    // Mark latest comparison as failed.


                    $error(                                    // Report the phantom-read failure.

                        "fifo_async_model: DUT accepted a read while reference queue was empty; actual data=0x%0h",

                        out_data                               // Print the unexpected DUT data value.

                    );                                        // End error report.


                end else begin                                // Enter normal scoreboard path when expected data exists.


                    expected_read = model_queue.pop_front();   // REMOVE AND RETURN exactly one oldest expected FIFO element.


                    last_expected_read = expected_read;        // Preserve expected value for waveform/debug inspection.

                    last_actual_read = out_data;               // Preserve actual DUT value sampled for the accepted read.


                    if (out_data !== expected_read) begin      // Compare actual DUT output against ideal FIFO ordering.

                        data_mismatches++;                     // Count data corruption/reordering/loss/duplication symptom.

                        last_read_match = 1'b0;                // Mark most recent comparison as failed.


                        $error(                                // Report the mismatch while allowing regression to continue.

                            "fifo_async_model: read mismatch: expected=0x%0h actual=0x%0h",

                            expected_read,                     // Print expected FIFO-head value.

                            out_data                           // Print actual DUT output value.

                        );                                    // End mismatch diagnostic.


                    end else begin                            // Enter successful scoreboard-comparison path.

                        last_read_match = 1'b1;                // Mark most recent accepted read as correct.

                    end                                       // End successful comparison path.


                    accepted_reads++;                         // Count exactly one legal accepted DUT read.

                end                                           // End expected-data-present branch.

            end                                               // End accepted-read processing.


            // =================================================================
            // Process WRITE
            // =================================================================

            if (model_write_fire) begin                        // Enter abstract enqueue path for accepted DUT write.

                model_queue.push_back(in_data);                // Append accepted producer payload to ideal FIFO tail.

                accepted_writes++;                             // Count exactly one legal accepted DUT write.

            end                                               // End accepted-write processing.


            // =================================================================
            // Simultaneous-transfer accounting
            // =================================================================

            if (model_write_fire && model_read_fire) begin     // Detect both domains accepting a transaction in the same simulation event.

                simultaneous_transfers++;                      // Count concurrent cross-domain activity.

            end                                               // End simultaneous-transfer accounting.


            // =================================================================
            // Update abstract logical occupancy
            // =================================================================

            model_count = model_queue.size();                  // Derive occupancy directly from number of stored expected elements.


            model_logical_empty =                              // Calculate ideal instantaneous empty state.

                (model_count == 0);                            // Model is empty when no accepted unread entries remain.


            model_logical_full =                               // Calculate ideal instantaneous full state.

                (model_count == DEPTH);                        // Model is logically full when exactly DEPTH entries remain outstanding.


            // =================================================================
            // Internal model consistency checks
            // =================================================================

            if (model_count > DEPTH) begin                     // Detect DUT accepting more unread writes than configured capacity permits.

                $fatal(                                       // Stop immediately because FIFO capacity contract has been violated.

                    1,                                        // Return nonzero simulator status.

                    "fifo_async_model: logical occupancy %0d exceeds DEPTH %0d",

                    model_count,                              // Report abstract outstanding-entry count.

                    DEPTH                                     // Report configured FIFO capacity.

                );                                            // End capacity-violation diagnostic.

            end                                               // End capacity consistency check.


            if (accepted_reads > accepted_writes) begin        // Detect impossible transaction-conservation violation.

                $fatal(                                       // Stop because FIFO cannot consume more accepted values than were written.

                    1,                                        // Return nonzero simulator status.

                    "fifo_async_model: accepted_reads=%0d exceeds accepted_writes=%0d",

                    accepted_reads,                           // Report accepted read count.

                    accepted_writes                           // Report accepted write count.

                );                                            // End conservation diagnostic.

            end                                               // End transaction-conservation check.

        end                                                   // End normal behavioral-model operation.

    end                                                       // End centralized dual-clock monitor.


endmodule                                                      // End asynchronous FIFO behavioral reference model.


`default_nettype wire                                          // Restore normal implicit-net behavior for subsequently compiled source.
