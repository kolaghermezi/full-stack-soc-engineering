`timescale 1ns/1ps                                      // Set simulation time unit to 1 ns and time precision to 1 ps.

module fifo_sync_model #(                               // Begin declaration of the behavioral FIFO reference model.
    parameter int unsigned DATA_WIDTH = 32,             // Define configurable width of each FIFO data word.
    parameter int unsigned DEPTH      = 16              // Define configurable maximum number of entries in the FIFO.
)(                                                      // Begin the module port declaration.

    input  logic                         clk,           // Single clock used by the synchronous FIFO model.
    input  logic                         rst_n,         // Active-low synchronous reset.

    input  logic                         in_valid,      // Producer asserts this when in_data contains a valid item.
    output logic                         in_ready,      // Model asserts this when it can accept a new input item.
    input  logic [DATA_WIDTH-1:0]        in_data,       // Input data presented by the producer.

    output logic                         out_valid,     // Model asserts this when an output item is available.
    input  logic                         out_ready,     // Consumer asserts this when it is ready to consume an item.
    output logic [DATA_WIDTH-1:0]        out_data,      // Registered output data returned by the reference model.

    output logic                         full,          // Asserted when the FIFO contains DEPTH entries.
    output logic                         empty,         // Asserted when the FIFO contains zero entries.
    output logic [$clog2(DEPTH+1)-1:0]   occupancy,     // Number of entries currently stored in the model.

    output longint unsigned accepted_writes,            // Running count of successfully accepted write transactions.
    output longint unsigned accepted_reads,             // Running count of successfully accepted read transactions.
    output longint unsigned simultaneous_ops,           // Running count of cycles containing both a read and a write.
    output longint unsigned overflow_attempts,          // Running count of write requests made while full.
    output longint unsigned underflow_attempts          // Running count of read requests made while empty.

);                                                      // End module port list.


    // ========================================================================
    // Local constants
    // ========================================================================

    localparam int unsigned COUNT_WIDTH =                // Declare local constant for occupancy width.
        $clog2(DEPTH + 1);                               // Compute enough bits to represent values from 0 through DEPTH.


    // ========================================================================
    // Behavioral storage
    // ========================================================================

    logic [DATA_WIDTH-1:0] model_queue[$];               // Dynamic SystemVerilog queue used as the ideal FIFO data store.

    int unsigned model_count;                            // Independent abstract occupancy counter for model state.


    // ========================================================================
    // Internal transaction indicators
    // ========================================================================

    logic write_fire;                                    // True when an input transaction is successfully accepted.
    logic read_fire;                                     // True when an output transaction is successfully accepted.


    // ========================================================================
    // Parameter validation
    // ========================================================================

    initial begin                                        // Execute parameter checks once at simulation startup.

        if (DATA_WIDTH < 1) begin                        // Detect illegal zero-width or negative-width configuration.

            $fatal(                                      // Terminate simulation because model configuration is invalid.
                1,                                       // Return a nonzero simulator exit status.
                "fifo_sync_model: DATA_WIDTH must be >= 1" // Print descriptive parameter error.
            );                                           // End fatal call.

        end                                              // End DATA_WIDTH legality check.


        if (DEPTH < 2) begin                             // Detect FIFO depths outside the chosen library contract.

            $fatal(                                      // Terminate simulation for invalid FIFO depth.
                1,                                       // Return a nonzero simulator exit status.
                "fifo_sync_model: DEPTH must be >= 2"    // Print descriptive depth error.
            );                                           // End fatal call.

        end                                              // End DEPTH legality check.

    end                                                  // End parameter validation block.


    // ========================================================================
    // Combinational status and handshake logic
    // ========================================================================

    always_comb begin                                    // Continuously derive interface state from model_count.

        occupancy = COUNT_WIDTH'(model_count);           // Convert abstract integer occupancy into fixed-width output signal.

        empty = (model_count == 0);                      // FIFO is empty when no entries are stored.

        full = (model_count == DEPTH);                   // FIFO is full when stored-entry count reaches configured capacity.

        in_ready = !full;                                // Strict boundary policy: reject writes whenever FIFO is full.

        out_valid = !empty;                              // Output is valid whenever at least one item is stored.

        write_fire = in_valid && in_ready;               // Write transaction occurs only when producer-valid and FIFO-ready.

        read_fire = out_valid && out_ready;              // Read transaction occurs only when FIFO-valid and consumer-ready.

    end                                                  // End combinational interface logic.


    // ========================================================================
    // Sequential behavioral model
    // ========================================================================
    //
    // This is verification code, not synthesizable RTL.
    //
    // Blocking assignments are intentionally used here so that the model's
    // queue, count, statistics, and consistency checks all reflect the same
    // logical transaction immediately within the current simulation event.
    // ========================================================================

    always @(posedge clk) begin                          // Update behavioral model on every rising clock edge.

        if (!rst_n) begin                                // Enter synchronous reset behavior when rst_n is low.


            // ----------------------------------------------------------------
            // Reset data state
            // ----------------------------------------------------------------

            model_queue.delete();                        // Remove all elements from the behavioral queue.

            model_count = 0;                             // Reset abstract occupancy count to zero.

            out_data = '0;                               // Reset registered expected output data to all zeros.


            // ----------------------------------------------------------------
            // Reset statistics
            // ----------------------------------------------------------------

            accepted_writes = 0;                         // Clear successful-write counter.

            accepted_reads = 0;                          // Clear successful-read counter.

            simultaneous_ops = 0;                        // Clear simultaneous read/write counter.

            overflow_attempts = 0;                       // Clear rejected-full-write counter.

            underflow_attempts = 0;                      // Clear rejected-empty-read counter.


        end else begin                                   // Enter normal FIFO operation when reset is inactive.


            // =================================================================
            // Boundary-request accounting
            // =================================================================

            if (in_valid && full) begin                  // Detect producer requesting a write while model is full.

                overflow_attempts++;                     // Count one blocked write request.

            end                                          // End overflow-attempt detection.


            if (out_ready && empty) begin                // Detect consumer requesting a read while model is empty.

                underflow_attempts++;                    // Count one blocked read request.

            end                                          // End underflow-attempt detection.


            // =================================================================
            // Read transaction
            // =================================================================
            //
            // pop_front() both:
            //   1. returns the oldest FIFO element
            //   2. removes that element from the queue
            //
            // This naturally implements FIFO ordering.
            // =================================================================

            if (read_fire) begin                         // Execute read only when valid/ready handshake succeeds.

                out_data = model_queue.pop_front();      // Remove oldest item and place its value on registered model output.

                accepted_reads++;                        // Count one successfully accepted read transaction.

            end                                          // End read transaction.


            // =================================================================
            // Write transaction
            // =================================================================
            //
            // push_back() appends newly accepted data to the tail of the queue.
            // =================================================================

            if (write_fire) begin                        // Execute write only when valid/ready handshake succeeds.

                model_queue.push_back(in_data);          // Append accepted input data to the end of the FIFO queue.

                accepted_writes++;                       // Count one successfully accepted write transaction.

            end                                          // End write transaction.


            // =================================================================
            // Occupancy update
            // =================================================================
            //
            // write read
            //   0    0   -> no occupancy change
            //   0    1   -> occupancy - 1
            //   1    0   -> occupancy + 1
            //   1    1   -> no occupancy change
            // =================================================================

            case ({write_fire, read_fire})               // Examine accepted write/read combination for this clock edge.

                2'b10: begin                             // Write accepted and no read accepted.

                    model_count++;                       // Increase logical occupancy by one.

                end                                      // End write-only case.


                2'b01: begin                             // Read accepted and no write accepted.

                    model_count--;                       // Decrease logical occupancy by one.

                end                                      // End read-only case.


                default: begin                           // Covers both 2'b00 and 2'b11.

                    // No update is required.             // Neither operation or simultaneous operations leave count unchanged.

                end                                      // End default occupancy behavior.

            endcase                                      // Finish occupancy update logic.


            // =================================================================
            // Simultaneous transaction accounting
            // =================================================================

            if (write_fire && read_fire) begin           // Detect concurrent accepted read and write.

                simultaneous_ops++;                      // Count simultaneous operation for coverage/statistics.

            end                                          // End simultaneous-operation accounting.


            // =================================================================
            // Internal model consistency checks
            // =================================================================
            //
            // These checks validate the REFERENCE MODEL itself.
            //
            // model_queue stores the actual expected data ordering.
            // model_count independently tracks logical occupancy.
            //
            // If these disagree, the verification model contains a bug.
            // =================================================================


            if (model_queue.size() != model_count) begin // Verify queue storage length equals independent logical occupancy.

                $fatal(                                  // Stop immediately because reference model has become inconsistent.
                    1,                                   // Return failing simulator status.
                    "fifo_sync_model internal error: queue size %0d != model_count %0d", // Explain inconsistency.
                    model_queue.size(),                  // Report actual dynamic queue length.
                    model_count                          // Report independently tracked logical occupancy.
                );                                       // End fatal call.

            end                                          // End queue/count consistency check.


            if (model_count > DEPTH) begin               // Detect impossible occupancy beyond FIFO capacity.

                $fatal(                                  // Stop immediately because model entered illegal state.
                    1,                                   // Return failing simulator status.
                    "fifo_sync_model internal error: model_count %0d exceeds DEPTH %0d", // Explain capacity violation.
                    model_count,                         // Report current abstract occupancy.
                    DEPTH                                // Report configured maximum occupancy.
                );                                       // End fatal call.

            end                                          // End capacity consistency check.


            if ((model_count == 0) &&
                (model_queue.size() != 0)) begin         // Additional sanity check for empty-model condition.

                $fatal(                                  // Abort because count says empty while queue still contains data.
                    1,                                   // Return failing simulator status.
                    "fifo_sync_model internal error: model_count is 0 but queue size is %0d",
                    model_queue.size()                   // Report unexpected remaining queue elements.
                );                                       // End fatal call.

            end                                          // End empty-state consistency check.


            if ((model_count == DEPTH) &&
                (model_queue.size() != DEPTH)) begin     // Additional sanity check for full-model condition.

                $fatal(                                  // Abort because count says full while queue length disagrees.
                    1,                                   // Return failing simulator status.
                    "fifo_sync_model internal error: model_count is DEPTH but queue size is %0d",
                    model_queue.size()                   // Report actual queue length.
                );                                       // End fatal call.

            end                                          // End full-state consistency check.


        end                                              // End normal-operation branch.

    end                                                  // End behavioral-model process.


endmodule                                                // End fifo_sync_model module definition.