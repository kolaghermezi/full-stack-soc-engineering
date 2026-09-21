`timescale 1ns/1ps                                           // Set simulation time unit to 1 ns and precision to 1 ps.

module tb_fifo_sync_random;                                  // Begin randomized FIFO verification testbench.


    localparam int unsigned DATA_WIDTH = 8;                  // Configure the regression to test 8-bit FIFO entries.
    localparam int unsigned DEPTH      = 4;                  // Configure this run to test a four-entry FIFO.
    localparam int unsigned NUM_CYCLES = 10000;              // Run ten thousand randomized traffic cycles.

    localparam int unsigned COUNT_WIDTH =                     // Define width needed for DUT/reference occupancy signals.
        $clog2(DEPTH + 1);                                   // Compute enough bits to represent occupancy from 0 through DEPTH.


    logic clk;                                               // Shared synchronous clock for both DUT and reference model.
    logic rst_n;                                             // Shared active-low synchronous reset.


    logic                  in_valid;                         // Random producer-valid stimulus sent to both implementations.
    logic [DATA_WIDTH-1:0] in_data;                          // Random input payload sent to both implementations.
    logic                  out_ready;                        // Random consumer-ready stimulus sent to both implementations.


    logic                   dut_in_ready;                    // DUT prediction of whether an input can be accepted.
    logic                   dut_out_valid;                   // DUT prediction that valid output data is available.
    logic [DATA_WIDTH-1:0]  dut_out_data;                    // Data returned by the actual synthesizable FIFO.
    logic                   dut_full;                        // DUT full-status output.
    logic                   dut_empty;                       // DUT empty-status output.
    logic [COUNT_WIDTH-1:0] dut_occupancy;                   // DUT's current number of stored entries.


    logic                   ref_in_ready;                    // Reference model's expected input-ready value.
    logic                   ref_out_valid;                   // Reference model's expected output-valid value.
    logic [DATA_WIDTH-1:0]  ref_out_data;                    // Reference model's expected output data.
    logic                   ref_full;                        // Reference model's expected full flag.
    logic                   ref_empty;                       // Reference model's expected empty flag.
    logic [COUNT_WIDTH-1:0] ref_occupancy;                   // Reference model's expected occupancy.


    longint unsigned ref_accepted_writes;                    // Reference count of successfully accepted writes.
    longint unsigned ref_accepted_reads;                     // Reference count of successfully accepted reads.
    longint unsigned ref_simultaneous_ops;                   // Reference count of simultaneous accepted read/write cycles.
    longint unsigned ref_overflow_attempts;                  // Reference count of producer requests made while full.
    longint unsigned ref_underflow_attempts;                 // Reference count of consumer requests made while empty.


    int unsigned cycle_count       = 0;                      // Track how many random stimulus cycles have been executed.
    int unsigned check_count       = 0;                      // Track how many DUT/reference comparisons were performed.
    int unsigned error_count       = 0;                      // Track total number of mismatches detected.

    int unsigned full_cycles       = 0;                      // Count how often the regression reaches the full state.
    int unsigned empty_cycles      = 0;                      // Count how often the regression reaches the empty state.
    int unsigned simultaneous_seen = 0;                      // Independently count simultaneous accepted transfers.

    int unsigned write_requests    = 0;                      // Count all producer write requests regardless of acceptance.
    int unsigned read_requests     = 0;                      // Count all consumer read requests regardless of acceptance.


    int unsigned seed = 32'h1A2B3C4D;                        // Fixed random seed so failures can be reproduced exactly.


    fifo_sync #(                                              // Instantiate the actual synthesizable FIFO under test.
        .DATA_WIDTH(DATA_WIDTH),                              // Configure DUT data width.
        .DEPTH     (DEPTH)                                    // Configure DUT FIFO depth.
    ) dut (                                                   // Name this instance "dut".
        .clk       (clk),                                     // Connect the shared testbench clock.
        .rst_n     (rst_n),                                   // Connect the shared reset.

        .in_valid  (in_valid),                                // Drive DUT input-valid from randomized producer stimulus.
        .in_ready  (dut_in_ready),                            // Observe DUT input-ready response.
        .in_data   (in_data),                                 // Drive DUT input payload from randomized data.

        .out_valid (dut_out_valid),                           // Observe DUT output-valid response.
        .out_ready (out_ready),                               // Drive DUT output-ready from randomized consumer stimulus.
        .out_data  (dut_out_data),                            // Observe data returned by DUT.

        .full      (dut_full),                                // Observe DUT full state.
        .empty     (dut_empty),                               // Observe DUT empty state.
        .occupancy (dut_occupancy)                            // Observe DUT occupancy.
    );                                                        // Finish DUT instantiation.


    fifo_sync_model #(                                        // Instantiate independent behavioral golden reference model.
        .DATA_WIDTH(DATA_WIDTH),                              // Give reference model same data width as DUT.
        .DEPTH     (DEPTH)                                    // Give reference model same logical capacity as DUT.
    ) ref_model (                                             // Name behavioral model instance "ref_model".
        .clk               (clk),                             // Drive model with same clock as DUT.
        .rst_n             (rst_n),                           // Drive model with same reset as DUT.

        .in_valid          (in_valid),                        // Give reference model same randomized input-valid.
        .in_ready          (ref_in_ready),                    // Observe independently predicted model input-ready.
        .in_data           (in_data),                         // Give reference model same randomized data payload.

        .out_valid         (ref_out_valid),                   // Observe independently predicted model output-valid.
        .out_ready         (out_ready),                       // Give reference model same randomized consumer-ready.
        .out_data          (ref_out_data),                    // Observe expected registered output data.

        .full              (ref_full),                        // Observe expected full state.
        .empty             (ref_empty),                       // Observe expected empty state.
        .occupancy         (ref_occupancy),                   // Observe expected occupancy.

        .accepted_writes   (ref_accepted_writes),             // Export successful write statistics from model.
        .accepted_reads    (ref_accepted_reads),              // Export successful read statistics from model.
        .simultaneous_ops  (ref_simultaneous_ops),            // Export simultaneous operation statistics.
        .overflow_attempts (ref_overflow_attempts),           // Export blocked-write/full-boundary statistics.
        .underflow_attempts(ref_underflow_attempts)            // Export blocked-read/empty-boundary statistics.
    );                                                        // Finish reference-model instantiation.


    initial begin                                             // Start a one-time clock initialization process.
        clk = 1'b0;                                           // Initialize clock to logic-low.
    end                                                       // End clock initialization block.

    always #5 clk = ~clk;                                    // Toggle clock every 5 ns to create a 10 ns / 100 MHz period.


    task automatic check_equal(                               // Define reusable scoreboard comparison task.
        input logic condition,                                // Boolean result indicating whether the comparison passed.
        input string message                                  // Human-readable description of the comparison being performed.
    );                                                        // End task argument declaration.
    begin                                                     // Begin task body.

        check_count++;                                        // Count this individual comparison.

        if (!condition) begin                                 // Enter failure branch whenever comparison evaluates false.

            $error(                                           // Report failure but allow simulation to continue gathering errors.
                "CYCLE %0d FAIL: %s",                         // Print cycle number followed by descriptive error text.
                cycle_count,                                  // Substitute current random-regression cycle number.
                message                                       // Substitute message explaining failed comparison.
            );                                                // End $error call.

            error_count++;                                    // Increment total number of DUT/reference mismatches.

        end                                                   // End failure branch.

    end                                                       // End comparison task body.
    endtask                                                   // Finish definition of check_equal task.


    task automatic reset_testbench;                           // Define reusable reset sequence for DUT and reference model.
    begin                                                     // Begin reset task.

        rst_n     = 1'b0;                                     // Assert active-low synchronous reset.
        in_valid  = 1'b0;                                     // Ensure producer does not request a write during reset.
        in_data   = '0;                                       // Clear input payload during reset.
        out_ready = 1'b0;                                     // Ensure consumer does not request a read during reset.

        repeat (3) @(posedge clk);                             // Hold reset active for three rising clock edges.

        rst_n = 1'b1;                                         // Deassert reset.

        @(posedge clk);                                       // Allow one normal rising edge after reset release.
        #1;                                                   // Wait for nonblocking assignments/combinational logic to settle.

        check_equal(                                          // Compare DUT and reference empty flags after reset.
            dut_empty === ref_empty,                          // Require exact four-state equality.
            "empty mismatch after reset"                      // Describe comparison if failure occurs.
        );                                                    // End empty comparison.

        check_equal(                                          // Compare DUT and reference full flags after reset.
            dut_full === ref_full,                            // Require exact full-status agreement.
            "full mismatch after reset"                       // Describe mismatch if found.
        );                                                    // End full comparison.

        check_equal(                                          // Compare DUT and reference occupancy after reset.
            dut_occupancy == ref_occupancy,                   // Require identical occupancy counts.
            "occupancy mismatch after reset"                  // Describe mismatch if found.
        );                                                    // End occupancy comparison.

        check_equal(                                          // Compare input-ready behavior after reset.
            dut_in_ready === ref_in_ready,                    // DUT and reference must agree on acceptance capability.
            "in_ready mismatch after reset"                   // Describe mismatch if found.
        );                                                    // End input-ready comparison.

        check_equal(                                          // Compare output-valid behavior after reset.
            dut_out_valid === ref_out_valid,                  // DUT and model must agree whether valid data exists.
            "out_valid mismatch after reset"                  // Describe mismatch if found.
        );                                                    // End output-valid comparison.

    end                                                       // End reset task body.
    endtask                                                   // Finish reset_testbench task.


    task automatic compare_state(                             // Define scoreboard task that compares post-cycle DUT/model behavior.
        input logic read_happened                             // Tell task whether the just-completed edge accepted a read.
    );                                                        // End compare_state arguments.
    begin                                                     // Begin comparison task body.

        check_equal(                                          // Compare input-ready values.
            dut_in_ready === ref_in_ready,                    // DUT ready policy must match behavioral contract.
            "in_ready mismatch"                               // Error message for readiness mismatch.
        );                                                    // End ready comparison.

        check_equal(                                          // Compare output-valid values.
            dut_out_valid === ref_out_valid,                  // Both implementations must agree whether a readable item exists.
            "out_valid mismatch"                              // Error message for valid mismatch.
        );                                                    // End valid comparison.

        check_equal(                                          // Compare full flags.
            dut_full === ref_full,                            // DUT full state must equal model full state.
            "full mismatch"                                   // Error description.
        );                                                    // End full comparison.

        check_equal(                                          // Compare empty flags.
            dut_empty === ref_empty,                          // DUT empty state must equal model empty state.
            "empty mismatch"                                  // Error description.
        );                                                    // End empty comparison.

        check_equal(                                          // Compare exact number of stored entries.
            dut_occupancy == ref_occupancy,                   // Occupancy values must match after every clock transaction.
            $sformatf(                                        // Build a detailed mismatch message dynamically.
                "occupancy mismatch: DUT=%0d REF=%0d",        // Show both observed and expected counts.
                dut_occupancy,                                // Insert DUT occupancy.
                ref_occupancy                                 // Insert reference-model occupancy.
            )                                                 // Finish generated mismatch message.
        );                                                    // End occupancy comparison.

        if (read_happened) begin                              // Compare payload only when a read actually occurred.

            check_equal(                                      // Perform read-data scoreboard comparison.
                dut_out_data === ref_out_data,                // DUT returned payload must exactly match golden-model payload.
                $sformatf(                                    // Build detailed data mismatch message.
                    "read-data mismatch: DUT=0x%0h REF=0x%0h", // Show actual and expected values in hexadecimal.
                    dut_out_data,                             // Insert DUT output data.
                    ref_out_data                              // Insert reference output data.
                )                                             // Finish formatted mismatch message.
            );                                                // End read-data comparison.

        end                                                   // End conditional read-data verification.

    end                                                       // End compare_state body.
    endtask                                                   // Finish compare_state task.


    initial begin : random_regression                         // Begin main randomized-test process and name the block.

        logic write_fire_before_edge;                         // Store whether current stimulus will create a write transfer.
        logic read_fire_before_edge;                          // Store whether current stimulus will create a read transfer.

        int unsigned random_word;                             // Temporary variable used while initializing pseudorandom generator.


        rst_n     = 1'b1;                                     // Give reset a defined inactive startup value.
        in_valid  = 1'b0;                                     // Start with no producer write request.
        in_data   = '0;                                       // Start input bus at zero.
        out_ready = 1'b0;                                     // Start with consumer not requesting data.


        random_word = $urandom(seed);                         // Seed the pseudorandom generator reproducibly.


        $display("");                                         // Print blank line before regression banner.
        $display("============================================================"); // Print visual separator.
        $display("SYNCHRONOUS FIFO RANDOMIZED REGRESSION");    // Announce regression type.
        $display("============================================================"); // Print visual separator.
        $display("DATA_WIDTH : %0d", DATA_WIDTH);             // Print configured FIFO width.
        $display("DEPTH      : %0d", DEPTH);                  // Print configured FIFO depth.
        $display("NUM_CYCLES : %0d", NUM_CYCLES);             // Print number of random cycles to execute.
        $display("SEED       : 0x%08h", seed);                // Print reproducible random seed.
        $display("============================================================"); // Close regression banner.
        $display("");                                         // Print blank line.


        reset_testbench();                                    // Reset DUT and reference model before randomized traffic begins.


        for (cycle_count = 0;                                 // Initialize randomized cycle index.
             cycle_count < NUM_CYCLES;                        // Continue until requested cycle count is reached.
             cycle_count++) begin                             // Increment regression cycle counter each iteration.

            @(negedge clk);                                   // Change input stimulus halfway between DUT sampling edges.

            in_valid  = $urandom_range(0, 1);                 // Randomly choose whether producer requests a write.
            out_ready = $urandom_range(0, 1);                 // Randomly choose whether consumer requests a read.
            in_data   = DATA_WIDTH'($urandom);                // Generate a random payload and cast it to FIFO data width.


            if (in_valid) begin                               // Detect producer request regardless of whether accepted.
                write_requests++;                             // Count one additional write request.
            end                                               // End write-request accounting.

            if (out_ready) begin                              // Detect consumer request regardless of whether valid output exists.
                read_requests++;                              // Count one additional read request.
            end                                               // End read-request accounting.


            write_fire_before_edge =                          // Determine whether DUT will accept a write on upcoming rising edge.
                in_valid && dut_in_ready;                     // Write transfer requires both producer-valid and FIFO-ready.

            read_fire_before_edge =                           // Determine whether DUT will accept a read on upcoming rising edge.
                dut_out_valid && out_ready;                   // Read transfer requires both FIFO-valid and consumer-ready.


            if (dut_full) begin                               // Detect whether FIFO currently resides in full state.
                full_cycles++;                               // Track how often random traffic reaches full capacity.
            end                                               // End full-state accounting.

            if (dut_empty) begin                              // Detect whether FIFO currently resides in empty state.
                empty_cycles++;                              // Track how often random traffic reaches empty state.
            end                                               // End empty-state accounting.

            if (write_fire_before_edge && read_fire_before_edge) begin // Detect simultaneous accepted input/output transfers.
                simultaneous_seen++;                          // Count simultaneous transaction coverage event.
            end                                               // End simultaneous-operation accounting.


            @(posedge clk);                                   // Allow DUT and model to process randomized transaction.

            #1;                                               // Wait for sequential nonblocking updates and combinational settling.


            compare_state(read_fire_before_edge);             // Compare DUT state/data against reference model after transaction.

        end                                                   // End randomized cycle loop.


        @(negedge clk);                                       // Move to safe edge before removing randomized stimulus.

        in_valid  = 1'b0;                                     // Stop generating producer writes.
        in_data   = '0;                                       // Clear producer payload bus.
        out_ready = 1'b0;                                     // Stop generating consumer read requests.


        #1;                                                   // Allow final combinational outputs to settle.

        compare_state(1'b0);                                  // Perform one final state comparison without expecting read data.


        $display("");                                         // Print blank line before summary.
        $display("============================================================"); // Print summary separator.
        $display("RANDOMIZED REGRESSION SUMMARY");             // Announce summary section.
        $display("============================================================"); // Print summary separator.

        $display("Cycles executed            : %0d", NUM_CYCLES);      // Report total randomized cycles.
        $display("Checks executed            : %0d", check_count);     // Report total scoreboard comparisons.
        $display("Errors detected            : %0d", error_count);     // Report total mismatches.

        $display("");                                                  // Print blank line before traffic statistics.
        $display("Traffic:");                                          // Label traffic-statistics section.
        $display("  Write requests           : %0d", write_requests);  // Report all producer requests.
        $display("  Read requests            : %0d", read_requests);   // Report all consumer requests.
        $display("  Accepted writes          : %0d", ref_accepted_writes); // Report successful golden-model writes.
        $display("  Accepted reads           : %0d", ref_accepted_reads);  // Report successful golden-model reads.
        $display("  Simultaneous operations  : %0d", ref_simultaneous_ops); // Report simultaneous successful transfers.

        $display("");                                                  // Print blank line before boundary statistics.
        $display("Boundary exercise:");                                // Label boundary-condition coverage statistics.
        $display("  Full-state cycles        : %0d", full_cycles);    // Report number of cycles FIFO reached full.
        $display("  Empty-state cycles       : %0d", empty_cycles);   // Report number of cycles FIFO reached empty.
        $display("  Overflow attempts        : %0d", ref_overflow_attempts); // Report attempted writes while full.
        $display("  Underflow attempts       : %0d", ref_underflow_attempts); // Report attempted reads while empty.
        $display("  Simultaneous seen by TB  : %0d", simultaneous_seen); // Report independently observed simultaneous handshakes.

        $display("");                                                  // Print blank line before final-state section.
        $display("Final state:");                                      // Label final-state information.
        $display("  DUT occupancy            : %0d", dut_occupancy);  // Show actual final number of DUT entries.
        $display("  REF occupancy            : %0d", ref_occupancy);  // Show expected final model occupancy.
        $display("  DUT full                 : %0b", dut_full);       // Show DUT's final full status.
        $display("  DUT empty                : %0b", dut_empty);      // Show DUT's final empty status.

        $display("============================================================"); // End regression statistics block.


        if (error_count == 0) begin                            // Enter success path only when no mismatches were recorded.

            $display("");                                      // Print blank line before PASS banner.
            $display("============================================================"); // Print separator.
            $display("ALL RANDOMIZED FIFO CHECKS PASSED");     // Announce successful randomized verification.
            $display("============================================================"); // Print separator.

        end else begin                                         // Enter failure path if at least one mismatch exists.

            $display("");                                      // Print blank line before failure banner.
            $display("============================================================"); // Print separator.
            $display("RANDOMIZED FIFO REGRESSION FAILED");      // Announce regression failure.
            $display("============================================================"); // Print separator.

            $fatal(                                            // Terminate simulation with a failing exit status.
                1,                                             // Use nonzero fatal code.
                "%0d randomized checks failed",                // Report number of mismatches.
                error_count                                    // Supply accumulated failure count.
            );                                                 // End fatal call.

        end                                                    // End pass/fail branch.


        if (ref_accepted_writes == 0) begin                    // Ensure random stimulus actually exercised writes.
            $fatal(                                            // Treat a write-free run as useless verification.
                1,                                             // Use nonzero simulation status.
                "Random regression was ineffective: no writes were accepted" // Explain stimulus-quality failure.
            );                                                 // End fatal call.
        end                                                    // End write-coverage quality check.

        if (ref_accepted_reads == 0) begin                     // Ensure random stimulus actually exercised reads.
            $fatal(                                            // Treat read-free run as ineffective.
                1,                                             // Use nonzero simulation status.
                "Random regression was ineffective: no reads were accepted" // Explain stimulus-quality failure.
            );                                                 // End fatal call.
        end                                                    // End read-coverage quality check.

        if (full_cycles == 0) begin                            // Check whether regression ever reached FIFO full state.
            $warning(                                          // Warn rather than fail because random stimulus is probabilistic.
                "Random regression never observed FIFO full state" // Explain missing coverage condition.
            );                                                 // End warning.
        end                                                    // End full-state coverage check.

        if (empty_cycles == 0) begin                           // Check whether regression ever reached FIFO empty state.
            $warning(                                          // Warn if this important boundary was missed.
                "Random regression never observed FIFO empty state" // Explain missing boundary coverage.
            );                                                 // End warning.
        end                                                    // End empty-state coverage check.

        if (ref_simultaneous_ops == 0) begin                   // Check whether concurrent read/write behavior was exercised.
            $warning(                                          // Warn if simultaneous operation never occurred.
                "Random regression never exercised simultaneous read/write" // Explain missing concurrency coverage.
            );                                                 // End warning.
        end                                                    // End simultaneous-operation coverage check.


        $finish;                                               // End successful simulation cleanly.

    end                                                       // End main random_regression initial block.


endmodule                                                     // End randomized FIFO testbench module.