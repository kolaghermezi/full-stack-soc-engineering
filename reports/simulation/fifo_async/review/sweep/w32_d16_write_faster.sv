`timescale 1ns/1ps                                              // Use 1 ns simulation units and 1 ps precision to match the DUT and reference model.



`default_nettype none                                           // Disable accidental implicit wires caused by misspelled signal names.





module tb_fifo_async_random;                                    // Begin the top-level randomized verification environment.







    // ========================================================================

    // DUT / regression configuration

    // ========================================================================



    localparam int unsigned DATA_WIDTH = 32;                     // Use 8-bit payloads so large randomized regressions remain easy to inspect.



    localparam int unsigned DEPTH = 16;                          // Use a shallow FIFO so full, empty, and pointer wraparound occur frequently.



    localparam int unsigned RANDOM_WR_CYCLES = 10_000;          // Run randomized stimulus for ten thousand write-domain clock cycles.



    localparam int unsigned WRITE_PROB_PERCENT = 90;            // Request a new write approximately seventy percent of eligible producer cycles.



    localparam int unsigned READ_READY_PROB_PERCENT = 30;       // Assert consumer readiness on approximately fifty-five percent of read cycles.



    localparam int unsigned MAX_DRAIN_CYCLES = 500;             // Bound end-of-test drain time so a broken FIFO cannot hang forever.



    localparam logic [31:0] WR_SEED = 32'h1A2B_3C4D;            // Fixed write-side pseudo-random seed for deterministic replay.



    localparam logic [31:0] RD_SEED = 32'hC001_D00D;            // Independent fixed read-side pseudo-random seed for deterministic replay.







    // ========================================================================

    // Clock timing

    //

    // Write domain:

    //

    //     10 ns period = 100 MHz

    //

    // Read domain:

    //

    //     14 ns period ~= 71.43 MHz

    //

    // A phase offset ensures the domains do not begin aligned.

    // ========================================================================



    localparam time WR_HALF_PERIOD = 5ns;                       // Write clock changes state every 5 ns.



    localparam time RD_HALF_PERIOD = 7ns;                       // Read clock changes state every 7 ns.



    localparam time RD_PHASE_OFFSET = 2ns;                      // Delay read-clock startup by 2 ns relative to write clock.







    // ========================================================================

    // DUT write-domain signals

    // ========================================================================



    logic wr_clk;                                               // Independent clock governing the DUT write domain.



    logic wr_rst_n;                                             // Active-low synchronous write-domain reset.



    logic in_valid;                                             // Producer asserts valid when in_data contains a pending FIFO element.



    logic in_ready;                                             // DUT asserts ready when the pending element can be accepted.



    logic [DATA_WIDTH-1:0] in_data;                             // Randomly generated producer payload.



    logic full;                                                 // DUT write-domain full status.







    // ========================================================================

    // DUT read-domain signals

    // ========================================================================



    logic rd_clk;                                               // Independent clock governing the DUT read domain.



    logic rd_rst_n;                                             // Active-low synchronous read-domain reset.



    logic out_valid;                                            // DUT asserts valid when out_data represents a readable FIFO element.



    logic out_ready;                                            // Randomized consumer readiness.



    logic [DATA_WIDTH-1:0] out_data;                            // FWFT/show-ahead data produced by the DUT.



    logic empty;                                                // DUT read-domain empty status.







    // ========================================================================

    // Behavioral reference-model outputs

    // ========================================================================



    int unsigned model_count;                                   // Number of accepted unread elements currently stored by the abstract model.



    logic model_logical_empty;                                  // Abstract model reports zero outstanding items.



    logic model_logical_full;                                   // Abstract model reports exactly DEPTH outstanding items.



    longint unsigned accepted_writes;                           // Number of DUT writes observed and accepted by the model.



    longint unsigned accepted_reads;                            // Number of DUT reads observed and accepted by the model.



    longint unsigned blocked_writes;                            // Number of producer requests blocked by DUT backpressure.



    longint unsigned blocked_reads;                             // Number of consumer requests attempted while DUT had no valid item.



    longint unsigned simultaneous_transfers;                    // Number of timestamps containing accepted activity from both domains.



    longint unsigned data_mismatches;                           // Number of data/order failures detected by the reference-model scoreboard.



    logic [DATA_WIDTH-1:0] last_expected_read;                  // Most recently expected FIFO value.



    logic [DATA_WIDTH-1:0] last_actual_read;                    // Most recently observed DUT read value.



    logic last_read_match;                                      // Whether the most recent scoreboard comparison passed.







    // ========================================================================

    // Testbench control state

    // ========================================================================



    logic stop_request;                                         // Tell the producer to stop generating new traffic after the random interval.



    logic producer_done;                                        // Indicate that no pending producer transaction remains.



    logic drain_mode;                                           // Force consumer readiness high while draining remaining FIFO contents.







    // ========================================================================

    // Pseudo-random-generator states

    //

    // Separate generator states avoid races between the write and read

    // stimulus threads when their clock edges happen to coincide.

    // ========================================================================



    logic [31:0] wr_prng_state;                                 // Current deterministic pseudo-random state for producer decisions/data.



    logic [31:0] rd_prng_state;                                 // Current deterministic pseudo-random state for consumer decisions.







    // ========================================================================

    // Testbench statistics / coverage-like counters

    // ========================================================================



    longint unsigned wr_clock_cycles;                           // Count active write-domain clock cycles after reset.



    longint unsigned rd_clock_cycles;                           // Count active read-domain clock cycles after reset.



    longint unsigned producer_valid_cycles;                     // Count write cycles during which producer valid was asserted.



    longint unsigned consumer_ready_cycles;                     // Count read cycles during which consumer ready was asserted.



    longint unsigned full_cycles;                               // Count write-domain cycles during which full was observed.



    longint unsigned empty_cycles;                              // Count read-domain cycles during which empty was observed.



    longint unsigned write_fire_count_tb;                       // Independently count successful write handshakes observed by the testbench.



    longint unsigned read_fire_count_tb;                        // Independently count successful read handshakes observed by the testbench.



    longint unsigned full_entries;                              // Count transitions into the full state.



    longint unsigned empty_entries;                             // Count transitions into the empty state.



    logic full_prev;                                            // Remember previous sampled full state for transition detection.



    logic empty_prev;                                           // Remember previous sampled empty state for transition detection.







    // ========================================================================

    // Generic self-check bookkeeping

    // ========================================================================



    int unsigned check_count;                                   // Count final regression checks executed.



    int unsigned error_count;                                   // Count failed final regression checks.



    longint unsigned wr_assertion_checks;



    longint unsigned wr_assertion_failures;



    longint unsigned rd_assertion_checks;



    longint unsigned rd_assertion_failures;



    longint unsigned env_assertion_checks;



    longint unsigned env_assertion_failures;







    // ========================================================================

    // DUT instantiation

    // ========================================================================



    fifo_async #(                                               // Instantiate the actual asynchronous FIFO RTL under verification.



        .DATA_WIDTH(DATA_WIDTH),                                // Configure DUT data width to match randomized test environment.



        .DEPTH(DEPTH)                                           // Configure DUT capacity to the small stress-oriented test depth.



    ) dut (                                                     // Name the RTL instance "dut".



        .wr_clk(wr_clk),                                        // Connect randomized environment write clock.



        .wr_rst_n(wr_rst_n),                                    // Connect write-domain reset.



        .in_valid(in_valid),                                    // Connect randomized producer-valid stimulus.



        .in_ready(in_ready),                                    // Observe DUT write-side backpressure.



        .in_data(in_data),                                      // Connect randomized producer payload.



        .full(full),                                            // Observe DUT write-domain full indication.



        .rd_clk(rd_clk),                                        // Connect independently generated read clock.



        .rd_rst_n(rd_rst_n),                                    // Connect read-domain reset.



        .out_valid(out_valid),                                  // Observe DUT read-side valid indication.



        .out_ready(out_ready),                                  // Connect randomized consumer readiness.



        .out_data(out_data),                                    // Observe FWFT FIFO output value.



        .empty(empty)                                           // Observe DUT read-domain empty indication.



    );                                                          // End DUT instantiation.



    fifo_async_assertions #(



        .DATA_WIDTH(DATA_WIDTH),



        .DEPTH(DEPTH)



    ) assertions (



        .wr_clk(wr_clk),



        .wr_rst_n(wr_rst_n),



        .in_valid(in_valid),



        .in_ready(in_ready),



        .in_data(in_data),



        .full(full),



        .write_fire(dut.write_fire),





        .rd_clk(rd_clk),



        .rd_rst_n(rd_rst_n),



        .out_valid(out_valid),



        .out_ready(out_ready),



        .out_data(out_data),



        .empty(empty),



        .read_fire(dut.read_fire),





        .wr_ptr_bin(dut.wr_ptr_bin),



        .wr_ptr_gray(dut.wr_ptr_gray),



        .rd_ptr_bin(dut.rd_ptr_bin),



        .rd_ptr_gray(dut.rd_ptr_gray),





        .wr_ptr_gray_sync1(dut.wr_ptr_gray_sync1),



        .wr_ptr_gray_sync2(dut.wr_ptr_gray_sync2),



        .rd_ptr_gray_sync1(dut.rd_ptr_gray_sync1),



        .rd_ptr_gray_sync2(dut.rd_ptr_gray_sync2),





        .wr_assertion_checks(wr_assertion_checks),



        .wr_assertion_failures(wr_assertion_failures),



        .rd_assertion_checks(rd_assertion_checks),



        .rd_assertion_failures(rd_assertion_failures),



        .env_assertion_checks(env_assertion_checks),



        .env_assertion_failures(env_assertion_failures)

    );







    // ========================================================================

    // Reference-model instantiation

    //

    // The model observes the SAME interface transactions as the DUT but does

    // not reproduce the DUT's pointer, Gray-code, CDC, or memory architecture.

    // ========================================================================



    fifo_async_model #(                                         // Instantiate the independent behavioral FIFO oracle.



        .DATA_WIDTH(DATA_WIDTH),                                // Match DUT payload width.



        .DEPTH(DEPTH)                                           // Match DUT logical FIFO capacity.



    ) ref_model (                                               // Name the independent behavioral instance "ref_model".



        .wr_clk(wr_clk),                                        // Let model observe the actual write clock.



        .wr_rst_n(wr_rst_n),                                    // Let model observe write-domain reset.



        .in_valid(in_valid),                                    // Let model observe producer requests.



        .in_ready(in_ready),                                    // Let model determine exactly which requests DUT accepted.



        .in_data(in_data),                                      // Let model record data from accepted writes.



        .rd_clk(rd_clk),                                        // Let model observe the actual read clock.



        .rd_rst_n(rd_rst_n),                                    // Let model observe read-domain reset.



        .out_valid(out_valid),                                  // Let model determine when DUT presents legal readable data.



        .out_ready(out_ready),                                  // Let model determine exactly which reads were accepted.



        .out_data(out_data),                                    // Let model compare actual DUT output against expected queue head.



        .model_count(model_count),                              // Expose abstract model occupancy for end-state checking.



        .model_logical_empty(model_logical_empty),              // Expose abstract logical empty state for debugging/statistics.



        .model_logical_full(model_logical_full),                // Expose abstract logical full state for debugging/statistics.



        .accepted_writes(accepted_writes),                      // Receive reference-model successful-write count.



        .accepted_reads(accepted_reads),                        // Receive reference-model successful-read count.



        .blocked_writes(blocked_writes),                        // Receive reference-model blocked-write count.



        .blocked_reads(blocked_reads),                          // Receive reference-model blocked-read count.



        .simultaneous_transfers(simultaneous_transfers),        // Receive simultaneous-domain-activity count.



        .data_mismatches(data_mismatches),                      // Receive scoreboard mismatch count.



        .last_expected_read(last_expected_read),                // Observe most recent expected read value.



        .last_actual_read(last_actual_read),                    // Observe most recent actual DUT read value.



        .last_read_match(last_read_match)                       // Observe most recent scoreboard comparison result.



    );                                                          // End behavioral-model instantiation.







    // ========================================================================

    // Deterministic xorshift32 pseudo-random generator

    //

    // This avoids relying on simulator-specific $urandom behavior and makes

    // each regression exactly reproducible from WR_SEED / RD_SEED.

    // ========================================================================



    function automatic logic [31:0] prng_next(                 // Define pure deterministic pseudo-random-state transformation.



        input logic [31:0] state                               // Receive current 32-bit generator state.



    );                                                         // End function argument declaration.



        logic [31:0] value;                                    // Temporary variable used for the xorshift transformation.



    begin                                                      // Begin function implementation.



        value = state;                                         // Copy input state into temporary working variable.



        value = value ^ (value << 13);                          // Apply first xorshift mixing operation.



        value = value ^ (value >> 17);                          // Apply second xorshift mixing operation.



        value = value ^ (value << 5);                           // Apply final xorshift mixing operation.



        prng_next = value;                                      // Return transformed value as next deterministic random state.



    end                                                        // End function body.



    endfunction                                                 // End pseudo-random generator function.







    // ========================================================================

    // Generic final-result checker

    // ========================================================================



    task automatic check(                                      // Define reusable final regression assertion helper.



        input logic condition,                                 // Receive Boolean condition that must evaluate exactly true.



        input string message                                   // Receive human-readable description of the requirement.



    );                                                         // End task argument declaration.



    begin                                                      // Begin check helper body.



        check_count++;                                         // Count another executed regression requirement.



        if (condition !== 1'b1) begin                          // Treat zero/X/Z as a failed regression condition.



            error_count++;                                     // Increment final error count.



            $error("FAIL: %s", message);                       // Print descriptive failure without stopping remaining checks.



        end else begin                                         // Enter passing-check branch.



            $display("PASS: %s", message);                     // Print successful verification result.



        end                                                    // End passing-check branch.



    end                                                        // End helper body.



    endtask                                                    // Finish generic check definition.







    // ========================================================================

    // Write clock generation

    // ========================================================================



    initial begin                                              // Initialize write clock once at simulation startup.



        wr_clk = 1'b0;                                         // Begin write clock low.



        forever #WR_HALF_PERIOD wr_clk = ~wr_clk;              // Toggle forever with configured 5 ns half-period.



    end                                                        // End write-clock generator.







    // ========================================================================

    // Read clock generation

    // ========================================================================



    initial begin                                              // Initialize independent read-clock process.



        rd_clk = 1'b0;                                         // Begin read clock low.



        #RD_PHASE_OFFSET;                                      // Introduce deliberate phase displacement from write clock.



        forever #RD_HALF_PERIOD rd_clk = ~rd_clk;              // Toggle forever with configured 7 ns half-period.



    end                                                        // End read-clock generator.







    // ========================================================================

    // Optional randomized-regression waveform

    //

    // Random runs can generate large VCD files. This is still enabled for the

    // initial development run; it can later be disabled for faster regressions.

    // ========================================================================



    initial begin                                              // Configure randomized-run waveform generation.



        $dumpfile("/tmp/fifo_async_random.vcd");                // Write complete random-regression waveform to /tmp.



        $dumpvars(0, tb_fifo_async_random);                     // Record all DUT/model/testbench signals for debug.



    end                                                        // End waveform setup.







    // ========================================================================

    // Global simulation watchdog

    // ========================================================================



    initial begin                                              // Begin independent simulation timeout protection.



        #5_000_000;                                            // Permit up to 5 ms of simulated time before declaring a hang.



        $fatal(                                                // Abort if randomized environment failed to terminate itself.



            1,                                                 // Return nonzero failure status.



            "GLOBAL TIMEOUT: fifo_async randomized regression did not complete" // Describe watchdog failure.



        );                                                     // End watchdog fatal.



    end                                                        // End watchdog process.







    // ========================================================================

    // Dual-domain reset

    // ========================================================================



    task automatic reset_dut;                                  // Define reusable reset procedure for both asynchronous domains.



    begin                                                      // Begin reset procedure.



        wr_rst_n = 1'b0;                                       // Assert write-domain synchronous reset.



        rd_rst_n = 1'b0;                                       // Assert read-domain synchronous reset.



        in_valid = 1'b0;                                       // Prevent write requests during reset.



        in_data = '0;                                          // Clear producer data during reset.



        out_ready = 1'b0;                                      // Prevent read requests during reset.





        fork                                                    // Hold reset long enough to be sampled independently by both clocks.



            begin                                              // Begin write-domain reset thread.



                repeat (5) @(posedge wr_clk);                   // Allow five write-domain reset edges.



            end                                                // End write reset thread.



            begin                                              // Begin read-domain reset thread.



                repeat (5) @(posedge rd_clk);                   // Allow five read-domain reset edges.



            end                                                // End read reset thread.



        join                                                    // Continue only after both domains observed reset repeatedly.





        @(negedge rd_clk);                                      // Release reset away from a read-domain active edge.



        wr_rst_n = 1'b1;                                       // Release write-domain reset.



        rd_rst_n = 1'b1;                                       // Release read-domain reset.





        fork                                                    // Allow both domains to settle into normal operation.



            begin                                              // Begin write-domain post-reset thread.



                repeat (3) @(posedge wr_clk);                   // Allow three normal write clock edges.



            end                                                // End write post-reset thread.



            begin                                              // Begin read-domain post-reset thread.



                repeat (3) @(posedge rd_clk);                   // Allow three normal read clock edges.



            end                                                // End read post-reset thread.



        join                                                    // Continue after both domains are fully active.





        #1;                                                     // Permit nonblocking/combinational outputs to settle.



    end                                                        // End reset procedure.



    endtask                                                    // Finish reset helper.







    // ========================================================================

    // Random producer

    //

    // IMPORTANT READY/VALID RULE:

    //

    // If in_valid=1 while in_ready=0, BOTH in_valid and in_data are held

    // stable until the FIFO eventually accepts the transaction.

    //

    // Randomizing data every cycle while stalled would violate the protocol.

    // ========================================================================



    initial begin : randomized_producer                        // Begin independently clocked randomized producer process.



        if (!$value$plusargs("WR_SEED=%h", wr_prng_state))
            wr_prng_state = WR_SEED;                               // Initialize deterministic producer random sequence.



        producer_done = 1'b0;                                  // Indicate producer has not yet completed.



        wait(wr_rst_n === 1'b1);                               // Do not generate traffic until write-domain reset is released.





        forever begin                                          // Continue producer operation until stop request is serviced.



            @(negedge wr_clk);                                 // Change producer signals only away from the DUT active write edge.





            if (!wr_rst_n) begin                               // Return producer to inactive state if reset is ever reasserted.



                in_valid = 1'b0;                               // Remove any pending valid transaction.



                in_data = '0;                                  // Clear producer payload.





            end else if (!producer_done) begin                 // Continue traffic generation until producer completes gracefully.





                if (in_valid && !write_accepted_review) begin               // Detect existing transaction currently blocked by DUT backpressure.



                    in_valid = in_valid;                        // Hold valid asserted exactly as ready/valid protocol requires.



                    in_data = in_data;                          // Hold pending payload stable until the DUT accepts it.





                end else if (stop_request) begin               // Stop only when no blocked pending transaction remains.



                    in_valid = 1'b0;                            // Stop issuing producer requests.



                    in_data = '0;                               // Clear producer data after final accepted/idle transaction.



                    producer_done = 1'b1;                       // Tell test coordinator that write stimulus has terminated cleanly.





                end else begin                                 // No blocked request exists, so choose the next randomized producer action.



                    wr_prng_state = prng_next(wr_prng_state);   // Generate next deterministic random decision value.





                    if ((wr_prng_state % 100) < WRITE_PROB_PERCENT) begin // Select a valid write according to configured probability.



                        in_valid = 1'b1;                        // Request a new FIFO write.



                        wr_prng_state = prng_next(wr_prng_state); // Advance generator again to obtain independent random payload bits.



                        in_data = wr_prng_state[DATA_WIDTH-1:0]; // Drive low DATA_WIDTH bits as randomized FIFO payload.





                    end else begin                             // Select an idle producer cycle.



                        in_valid = 1'b0;                        // Do not request a write this cycle.



                        in_data = '0;                           // Clear unused data bus for easier waveform inspection.



                    end                                        // End producer write/idle choice.





                end                                            // End producer state selection.





            end else begin                                     // Producer has completed randomized phase.



                in_valid = 1'b0;                               // Remain permanently inactive.



                in_data = '0;                                  // Keep payload cleared.



            end                                                // End producer-complete branch.





        end                                                    // End producer forever loop.



    end                                                        // End randomized producer process.







    // ========================================================================

    // Random consumer

    //

    // Unlike VALID, READY is allowed to change independently from cycle to

    // cycle, so the consumer can freely randomize out_ready.

    // ========================================================================



    initial begin : randomized_consumer                        // Begin independent randomized consumer process.



        if (!$value$plusargs("RD_SEED=%h", rd_prng_state))
            rd_prng_state = RD_SEED;                               // Initialize deterministic consumer random sequence.



        wait(rd_rst_n === 1'b1);                               // Wait until read-domain reset is released.





        forever begin                                          // Continue until simulation itself finishes.



            @(negedge rd_clk);                                 // Change consumer readiness away from active read edge.





            if (!rd_rst_n) begin                               // Return consumer to inactive state during reset.



                out_ready = 1'b0;                              // Suppress reads while read domain is reset.





            end else if (drain_mode) begin                     // During final drain, consume every available FIFO item.



                out_ready = 1'b1;                              // Hold consumer permanently ready to empty the FIFO.





            end else begin                                     // During randomized phase, independently randomize consumer readiness.



                rd_prng_state = prng_next(rd_prng_state);       // Generate next deterministic consumer decision value.



                out_ready =                                    // Compute consumer-ready state from configured probability.



                    ((rd_prng_state % 100) < READ_READY_PROB_PERCENT); // Assert readiness on approximately 55% of read cycles.



            end                                                // End consumer mode selection.





        end                                                    // End consumer forever loop.



    end                                                        // End randomized consumer process.







    // ========================================================================

    // Write-domain statistics monitor

    // ========================================================================



    always @(posedge wr_clk) begin                             // Sample write-side statistics on every active write edge.



        if (wr_rst_n) begin                                    // Ignore cycles while write-side reset is asserted.



            wr_clock_cycles++;                                 // Count one operational write-domain clock cycle.





            if (in_valid) begin                                // Track amount of producer-active traffic.



                producer_valid_cycles++;                       // Count cycle containing a producer-valid request.



            end                                                // End producer-valid statistic.





            if (in_valid && in_ready) begin                    // Detect accepted DUT write transaction.



                write_fire_count_tb++;                         // Independently count successful writes.



            end                                                // End accepted-write statistic.





            if (full) begin                                    // Detect cycle in which write domain reports FIFO full.



                full_cycles++;                                 // Count full-state exposure.



            end                                                // End full-state statistic.





            if (full && !full_prev) begin                      // Detect transition from not-full into full.



                full_entries++;                                // Count distinct visits to the full boundary.



            end                                                // End full-transition statistic.





            full_prev <= full;                                 // Remember current full state for next transition comparison.



        end                                                    // End operational write-domain statistics.



    end                                                        // End write-domain monitor.







    // ========================================================================

    // Read-domain statistics monitor

    // ========================================================================



    always @(posedge rd_clk) begin                             // Sample read-side statistics on every active read edge.



        if (rd_rst_n) begin                                    // Ignore cycles while read-side reset is asserted.



            rd_clock_cycles++;                                 // Count one operational read-domain cycle.





            if (out_ready) begin                               // Track cycles consumer was willing to accept data.



                consumer_ready_cycles++;                       // Count consumer-ready activity.



            end                                                // End consumer-ready statistic.





            if (out_valid && out_ready) begin                  // Detect accepted DUT read transaction.



                read_fire_count_tb++;                          // Independently count successful reads.



            end                                                // End accepted-read statistic.





            if (empty) begin                                   // Detect cycle in which read domain reports empty.



                empty_cycles++;                                // Count empty-state exposure.



            end                                                // End empty-state statistic.





            if (empty && !empty_prev) begin                    // Detect transition into empty.



                empty_entries++;                               // Count distinct visits to the empty boundary.



            end                                                // End empty-transition statistic.





            empty_prev <= empty;                               // Remember current empty state for next transition comparison.



        end                                                    // End operational read-domain statistics.



    end                                                        // End read-domain monitor.







    // ========================================================================

    // Main randomized-regression controller

    // ========================================================================



    initial begin : random_regression                          // Begin top-level randomized test coordination.





        // --------------------------------------------------------------------

        // Initialize all testbench-owned state

        // --------------------------------------------------------------------



        wr_rst_n = 1'b0;                                       // Begin with write-domain reset asserted.



        rd_rst_n = 1'b0;                                       // Begin with read-domain reset asserted.



        in_valid = 1'b0;                                       // Begin producer inactive.



        in_data = '0;                                          // Begin producer payload cleared.



        out_ready = 1'b0;                                      // Begin consumer inactive.



        stop_request = 1'b0;                                   // Allow randomized producer traffic.



        drain_mode = 1'b0;                                     // Do not force final drain yet.





        wr_clock_cycles = 0;                                   // Clear write-domain cycle statistic.



        rd_clock_cycles = 0;                                   // Clear read-domain cycle statistic.



        producer_valid_cycles = 0;                             // Clear producer-activity statistic.



        consumer_ready_cycles = 0;                             // Clear consumer-activity statistic.



        full_cycles = 0;                                       // Clear full-state statistic.



        empty_cycles = 0;                                      // Clear empty-state statistic.



        write_fire_count_tb = 0;                               // Clear independent accepted-write count.



        read_fire_count_tb = 0;                                // Clear independent accepted-read count.



        full_entries = 0;                                      // Clear full-boundary transition count.



        empty_entries = 0;                                     // Clear empty-boundary transition count.



        full_prev = 1'b0;                                      // Initialize previous full state.



        empty_prev = 1'b1;                                     // Initialize previous empty state.



        check_count = 0;                                       // Clear final-check count.



        error_count = 0;                                       // Clear final-error count.





        // --------------------------------------------------------------------

        // Announce configuration

        // --------------------------------------------------------------------



        $display("");                                          // Print blank line before regression banner.



        $display("============================================================"); // Print visual separator.



        $display("ASYNC FIFO RANDOMIZED REGRESSION");           // Announce test type.



        $display("============================================================"); // Print visual separator.



        $display("DATA_WIDTH              : %0d", DATA_WIDTH);  // Report test payload width.



        $display("DEPTH                   : %0d", DEPTH);       // Report FIFO capacity.



        $display("Random write cycles     : %0d", RANDOM_WR_CYCLES); // Report randomized-run duration.



        $display("Write probability       : %0d%%", WRITE_PROB_PERCENT); // Report producer activity probability.



        $display("Read-ready probability  : %0d%%", READ_READY_PROB_PERCENT); // Report consumer activity probability.



        $display("Write seed              : 0x%08h", WR_SEED); // Report producer seed for deterministic reproduction.



        $display("Read seed               : 0x%08h", RD_SEED); // Report consumer seed for deterministic reproduction.



        $display("============================================================"); // Close configuration banner.





        // --------------------------------------------------------------------

        // Reset DUT/model

        // --------------------------------------------------------------------



        reset_dut();                                           // Establish clean dual-domain empty state before randomized traffic.





        // --------------------------------------------------------------------

        // Execute randomized phase

        // --------------------------------------------------------------------



        repeat (RANDOM_WR_CYCLES) @(posedge wr_clk);           // Run environment for configured number of write-domain cycles.





        // --------------------------------------------------------------------

        // Gracefully stop producer

        // --------------------------------------------------------------------



        stop_request = 1'b1;                                   // Request producer stop creating new transactions.



        wait(producer_done === 1'b1);                          // Wait until any outstanding backpressured VALID transaction completes.





        // --------------------------------------------------------------------

        // Drain all accepted outstanding data

        // --------------------------------------------------------------------



        drain_mode = 1'b1;                                     // Force consumer ready high for final FIFO drain.





        begin : drain_timeout_block                            // Create local scope for bounded drain counter.



            int unsigned drain_cycles;                         // Count read cycles spent waiting for model queue to empty.



            drain_cycles = 0;                                  // Initialize drain timeout.





            while ((model_count != 0) &&                       // Continue until abstract queue contains no accepted unread items

                   (drain_cycles < MAX_DRAIN_CYCLES)) begin    // but never wait beyond configured timeout.



                @(posedge rd_clk);                             // Advance one read-domain cycle.



                drain_cycles++;                               // Count one drain cycle.



            end                                                // End drain wait loop.





            check(                                             // Verify abstract FIFO successfully drained.



                model_count == 0,                              // No accepted unread elements should remain.



                "reference model drains to zero outstanding entries" // Describe required drain condition.



            );                                                 // End drain-model check.



        end                                                    // End local drain timeout scope.





        // --------------------------------------------------------------------

        // Allow DUT CDC status to catch up after final read

        // --------------------------------------------------------------------



        repeat (5) @(posedge rd_clk);                           // Permit read-domain empty state to settle.



        repeat (5) @(posedge wr_clk);                           // Permit synchronized read pointer to propagate back into write domain.



        #1;                                                     // Allow nonblocking and combinational outputs to settle.





        // ====================================================================

        // Final regression checks

        // ====================================================================



        $display("");                                          // Print blank separator.



        $display("============================================================"); // Begin final verification checks.



        $display("FINAL RANDOMIZED CHECKS");                    // Announce final-check stage.



        $display("============================================================"); // Print separator.





        check(                                                 // Require zero model-detected data errors.



            data_mismatches == 0,                              // Any nonzero mismatch indicates corruption/order/loss/duplication.



            "reference-model scoreboard reports zero data mismatches" // Describe fundamental correctness condition.



        );                                                     // End mismatch check.





        check(                                                 // Require accepted write/read conservation after complete drain.



            accepted_writes == accepted_reads,                 // Every accepted write should eventually have one matching accepted read.



            "accepted write count equals accepted read count after drain" // Describe transaction conservation requirement.



        );                                                     // End conservation check.





        check(                                                 // Cross-check TB and model write accounting.



            write_fire_count_tb == accepted_writes,            // Two independently implemented monitors should agree.



            "testbench and reference model agree on accepted writes" // Describe accounting agreement.



        );                                                     // End write-accounting check.





        check(                                                 // Cross-check TB and model read accounting.



            read_fire_count_tb == accepted_reads,              // Two independently implemented monitors should agree.



            "testbench and reference model agree on accepted reads" // Describe accounting agreement.



        );                                                     // End read-accounting check.





        check(                                                 // Require logical model final state to be empty.



            model_logical_empty === 1'b1,                      // Abstract queue should contain no entries after drain.



            "reference model is logically empty at end of regression" // Describe expected final model state.



        );                                                     // End model-empty check.





        check(                                                 // Require DUT read domain to recognize final empty state.



            empty === 1'b1,                                    // DUT must eventually report no readable data.



            "DUT reports empty after randomized traffic is drained" // Describe final DUT state.



        );                                                     // End DUT-empty check.





        check(                                                 // Require write side to recognize available capacity after drain.



            full === 1'b0,                                     // Completely drained FIFO cannot remain permanently full.



            "DUT is not full after randomized traffic is drained" // Describe expected write-domain final state.



        );                                                     // End DUT-not-full check.





        check(                                                 // Ensure regression actually exercised useful traffic.



            accepted_writes > (DEPTH * 10),                    // Require substantially more than one FIFO depth worth of writes.



            "randomized run accepted substantially more than one FIFO depth of data" // Demonstrate repeated reuse/wraparound.



        );                                                     // End useful-traffic check.





        check(                                                 // Ensure full boundary was reached.



            full_entries > 0,                                  // At least one not-full → full transition must have occurred.



            "randomized run reached the FIFO full boundary"    // Demonstrate stress of write-side capacity logic.



        );                                                     // End full-boundary coverage check.





        check(                                                 // Ensure empty boundary was observed.



            empty_cycles > 0,                                  // At least one read-domain empty cycle must have occurred.



            "randomized run exercised FIFO empty behavior"     // Demonstrate read-side boundary exposure.



        );                                                     // End empty-boundary coverage check.







        // ====================================================================

        // Detailed statistics

        // ====================================================================



        $display(

            "Write assertion checks    : %0d",

            wr_assertion_checks

        );



        $display(

            "Write assertion failures  : %0d",

            wr_assertion_failures

        );



        $display(

            "Read assertion checks     : %0d",

            rd_assertion_checks

    );



        $display(

            "Read assertion failures   : %0d",

            rd_assertion_failures

        );



        $display(

            "Environment checks        : %0d",

            env_assertion_checks

        );



        $display(

            "Environment failures      : %0d",

            env_assertion_failures

        );



        $display("");                                          // Print blank line before statistics.



        $display("============================================================"); // Open statistics block.



        $display("RANDOMIZED REGRESSION STATISTICS");           // Announce statistics section.



        $display("============================================================"); // Print separator.



        $display("Write-domain cycles       : %0d", wr_clock_cycles); // Report operational write cycles.



        $display("Read-domain cycles        : %0d", rd_clock_cycles); // Report operational read cycles.



        $display("Producer-valid cycles     : %0d", producer_valid_cycles); // Report producer activity.



        $display("Consumer-ready cycles     : %0d", consumer_ready_cycles); // Report consumer activity.



        $display("Accepted writes (model)   : %0d", accepted_writes); // Report successful enqueue count.



        $display("Accepted reads (model)    : %0d", accepted_reads); // Report successful dequeue count.



        $display("Accepted writes (TB)      : %0d", write_fire_count_tb); // Report independent TB enqueue count.



        $display("Accepted reads (TB)       : %0d", read_fire_count_tb); // Report independent TB dequeue count.



        $display("Blocked writes            : %0d", blocked_writes); // Report producer backpressure exposure.



        $display("Blocked reads             : %0d", blocked_reads); // Report consumer empty-state exposure.



        $display("Full-state cycles         : %0d", full_cycles); // Report amount of time DUT spent full.



        $display("Empty-state cycles        : %0d", empty_cycles); // Report amount of time DUT spent empty.



        $display("Transitions into FULL     : %0d", full_entries); // Report distinct full-boundary visits.



        $display("Transitions into EMPTY    : %0d", empty_entries); // Report distinct empty-boundary visits.



        $display("Simultaneous transfers    : %0d", simultaneous_transfers); // Report coincident-domain transaction activity.



        $display("Data mismatches           : %0d", data_mismatches); // Report scoreboard failures.



        $display("Final model_count         : %0d", model_count); // Report final abstract occupancy.



        $display("Final DUT full            : %0b", full);       // Report final write status.



        $display("Final DUT empty           : %0b", empty);      // Report final read status.



        $display("Last expected read        : 0x%0h", last_expected_read); // Report last scoreboard expectation.



        $display("Last actual read          : 0x%0h", last_actual_read); // Report last DUT value compared.



        $display("Last read matched         : %0b", last_read_match); // Report final scoreboard comparison state.



        $display("============================================================"); // Close statistics block.







        // ====================================================================

        // Final PASS / FAIL summary

        // ====================================================================



        check(



            wr_assertion_failures == 0,



            "all write-domain assertions pass"



            );





        check(



            rd_assertion_failures == 0,



            "all read-domain assertions pass"



        );





        check(



            env_assertion_failures == 0,



            "all environment ready/valid assertions pass"



        );



        $display("");                                          // Print blank line before final summary.



        $display("============================================================"); // Open summary block.



        $display("ASYNC FIFO RANDOMIZED TEST SUMMARY");         // Announce final regression result.



        $display("============================================================"); // Print separator.



        $display("Checks executed : %0d", check_count);         // Report number of final requirements checked.



        $display("Errors detected : %0d", error_count);         // Report number of failed final checks.



        $display("============================================================"); // Close summary table.





        if ((error_count == 0) && (data_mismatches == 0)) begin // Require both final checks and per-transaction scoreboard to be clean.



            $display("");                                      // Print blank line before success banner.



            $display("============================================================"); // Print success separator.



            $display("ALL RANDOMIZED ASYNC FIFO CHECKS PASSED"); // Announce successful constrained-random verification.



            $display("============================================================"); // Print success separator.



        end else begin                                         // Enter regression-failure path.



            $display("");                                      // Print blank line before failure banner.



            $display("============================================================"); // Print failure separator.



            $display("RANDOMIZED ASYNC FIFO REGRESSION FAILED"); // Announce failing verification run.



            $display("============================================================"); // Print failure separator.



            $fatal(                                            // Terminate with nonzero simulator return status.



                1,                                             // Return failing process status.



                "Randomized async FIFO regression detected %0d final-check errors and %0d data mismatches", // Explain failure.



                error_count,                                   // Include final-check failure count.



                data_mismatches                                // Include per-read scoreboard mismatch count.



            );                                                 // End fatal regression report.



        end                                                    // End pass/fail branch.





        $finish;                                               // End successful randomized simulation cleanly.



    end                                                        // End randomized-regression controller.






    logic write_accepted_review = 1'b0;
    always @(posedge wr_clk)
        write_accepted_review <= wr_rst_n && in_valid && in_ready;

endmodule                                                      // End top-level randomized async FIFO testbench.





`default_nettype wire                                          // Restore ordinary implicit-net behavior for subsequently compiled files.
