`timescale 1ns/1ps                                              // Set simulation time unit to 1 ns and simulation precision to 1 ps.

`default_nettype none                                           // Disable implicit wire creation so misspelled signal names become compile errors.


module tb_fifo_async;                                           // Begin the top-level directed testbench for the asynchronous FIFO.


    // ========================================================================
    // Test configuration
    // ========================================================================

    localparam int unsigned DATA_WIDTH = 8;                     // Use small 8-bit data words so directed values are easy to recognize in logs and waveforms.

    localparam int unsigned DEPTH = 4;                          // Use the smallest legal FIFO depth so full/wraparound conditions are reached quickly.

    localparam int unsigned MAX_WAIT_CYCLES = 50;               // Limit status/handshake waits so a broken DUT cannot hang the simulation forever.


    // ========================================================================
    // DUT clock and reset signals
    // ========================================================================

    logic wr_clk;                                               // Clock driving the FIFO write domain.

    logic wr_rst_n;                                             // Active-low synchronous reset for the FIFO write domain.

    logic rd_clk;                                               // Independent clock driving the FIFO read domain.

    logic rd_rst_n;                                             // Active-low synchronous reset for the FIFO read domain.


    // ========================================================================
    // DUT write-side interface
    // ========================================================================

    logic                  in_valid;                            // Producer asserts this when in_data contains an item it wants to enqueue.

    logic                  in_ready;                            // DUT asserts this when the write domain can accept the current item.

    logic [DATA_WIDTH-1:0] in_data;                             // Producer data presented to the asynchronous FIFO.

    logic                  full;                                // Write-domain flag indicating that no additional item can currently be accepted.


    // ========================================================================
    // DUT read-side interface
    // ========================================================================

    logic                  out_valid;                           // DUT asserts this when out_data represents a valid FIFO-head item.

    logic                  out_ready;                           // Consumer asserts this when it is ready to consume the FIFO-head item.

    logic [DATA_WIDTH-1:0] out_data;                            // First-word-fall-through data currently present at the FIFO output.

    logic                  empty;                               // Read-domain flag indicating that no readable element is currently known to exist.


    // ========================================================================
    // Testbench bookkeeping
    // ========================================================================

    int unsigned test_count = 0;                               // Count every self-check performed by the testbench.

    int unsigned error_count = 0;                              // Count every failed self-check detected during the simulation.


    // ========================================================================
    // DUT instantiation
    // ========================================================================

    fifo_async #(                                              // Instantiate the asynchronous FIFO RTL being verified.

        .DATA_WIDTH(DATA_WIDTH),                               // Configure the DUT to use the testbench's 8-bit data width.

        .DEPTH(DEPTH)                                          // Configure the DUT to use the testbench's four-entry capacity.

    ) dut (                                                    // Name the FIFO instance "dut".

        .wr_clk(wr_clk),                                       // Connect the independently generated write-domain clock.

        .wr_rst_n(wr_rst_n),                                   // Connect the write-domain reset.

        .in_valid(in_valid),                                   // Connect producer-valid stimulus from the testbench.

        .in_ready(in_ready),                                   // Observe DUT write-side readiness.

        .in_data(in_data),                                     // Connect producer data stimulus.

        .full(full),                                           // Observe DUT write-domain full status.

        .rd_clk(rd_clk),                                       // Connect the independently generated read-domain clock.

        .rd_rst_n(rd_rst_n),                                   // Connect the read-domain reset.

        .out_valid(out_valid),                                 // Observe whether a readable FIFO-head item is available.

        .out_ready(out_ready),                                 // Connect consumer-ready stimulus.

        .out_data(out_data),                                   // Observe current FWFT FIFO-head data.

        .empty(empty)                                          // Observe DUT read-domain empty status.

    );                                                         // End DUT instantiation.


    // ========================================================================
    // Write-clock generation
    //
    // Write period = 10 ns.
    // Frequency    = 100 MHz.
    // ========================================================================

    initial begin                                              // Execute the write-clock initialization process once at simulation startup.

        wr_clk = 1'b0;                                         // Start the write clock in the low state.

    end                                                        // End write-clock initialization.

    always #5 wr_clk = ~wr_clk;                                // Toggle wr_clk every 5 ns to produce a 10 ns clock period.


    // ========================================================================
    // Read-clock generation
    //
    // Read period = 14 ns.
    // Frequency   ~= 71.43 MHz.
    //
    // The two clocks deliberately have different periods and a phase offset.
    // ========================================================================

    initial begin                                              // Execute the read-clock generation process once at simulation startup.

        rd_clk = 1'b0;                                         // Start the read clock in the low state.

        #2;                                                    // Offset the read clock by 2 ns so the two domains do not begin phase aligned.

        forever #7 rd_clk = ~rd_clk;                           // Toggle rd_clk every 7 ns forever to produce a 14 ns clock period.

    end                                                        // End read-clock generation process.


    // ========================================================================
    // Optional waveform generation
    // ========================================================================

    initial begin                                              // Execute waveform setup once when simulation begins.

        $dumpfile("/tmp/fifo_async_directed.vcd");              // Store the generated VCD waveform in /tmp for later GTKWave inspection.

        $dumpvars(0, tb_fifo_async);                            // Record all signals beneath the entire testbench hierarchy.

    end                                                        // End waveform setup block.


    // ========================================================================
    // Global simulation watchdog
    //
    // If a test accidentally waits forever because the DUT never changes state,
    // terminate the simulation instead of hanging indefinitely.
    // ========================================================================

    initial begin                                              // Start an independent timeout process at simulation time zero.

        #1_000_000;                                            // Permit up to 1,000,000 ns = 1 ms of simulation time.

        $fatal(                                                // Terminate simulation if the directed suite did not finish before the timeout.

            1,                                                 // Return a nonzero failing simulator exit status.

            "GLOBAL TIMEOUT: fifo_async directed testbench did not complete" // Explain why the watchdog terminated the simulation.

        );                                                     // End watchdog fatal diagnostic.

    end                                                        // End global watchdog process.


    // ========================================================================
    // Generic self-checking helper
    // ========================================================================

    task automatic check(                                     // Define a reusable task for evaluating one expected condition.

        input logic condition,                                // Receive the Boolean result of the condition being tested.

        input string message                                  // Receive a human-readable description of the expected behavior.

    );                                                        // End check-task argument declaration.

    begin                                                     // Begin check-task body.

        test_count++;                                         // Count this condition as one executed verification check.

        if (condition !== 1'b1) begin                         // Treat zero, X, or Z as a failed check rather than silently accepting unknown state.

            $error(                                           // Report a simulator error but allow the remaining directed tests to continue.

                "FAIL: %s",                                   // Format the failure message.

                message                                       // Insert the human-readable description supplied by the caller.

            );                                                // End simulator-error call.

            error_count++;                                    // Increment the total number of failed checks.

        end else begin                                        // Enter the successful-check branch when the condition is exactly logic one.

            $display(                                         // Print a visible PASS message to the terminal.

                "PASS: %s",                                   // Format the successful-check message.

                message                                       // Insert the human-readable check description.

            );                                                // End PASS display call.

        end                                                   // End success branch.

    end                                                       // End check-task body.

    endtask                                                   // Finish definition of the generic check task.


    // ========================================================================
    // Dual-domain reset helper
    //
    // Both sides are reset together because the FIFO specification states that
    // stored contents are invalid if only one domain is reset independently.
    // ========================================================================

    task automatic reset_dut;                                 // Define a reusable task that resets both asynchronous FIFO domains.

    begin                                                     // Begin reset task body.

        in_valid  = 1'b0;                                     // Prevent the producer from requesting a write during reset.

        in_data   = '0;                                       // Clear the producer data bus during reset.

        out_ready = 1'b0;                                     // Prevent the consumer from requesting a read during reset.

        wr_rst_n  = 1'b0;                                     // Assert the active-low write-domain synchronous reset.

        rd_rst_n  = 1'b0;                                     // Assert the active-low read-domain synchronous reset.


        fork                                                   // Wait for reset to be sampled multiple times in both unrelated clock domains.

            begin                                             // Begin write-domain reset-wait thread.

                repeat (4) @(posedge wr_clk);                  // Hold wr_rst_n low across four write-domain rising edges.

            end                                               // End write-domain reset-wait thread.

            begin                                             // Begin read-domain reset-wait thread.

                repeat (4) @(posedge rd_clk);                  // Hold rd_rst_n low across four read-domain rising edges.

            end                                               // End read-domain reset-wait thread.

        join                                                   // Wait until both reset-wait threads have completed.


        @(negedge rd_clk);                                     // Deassert reset away from the active read-clock edge.

        wr_rst_n = 1'b1;                                      // Release the write-domain reset.

        rd_rst_n = 1'b1;                                      // Release the read-domain reset.


        fork                                                   // Give each domain time to execute clean normal-operation cycles after reset release.

            begin                                             // Begin write-domain post-reset wait thread.

                repeat (2) @(posedge wr_clk);                  // Allow two normal write-domain clock edges.

            end                                               // End write-domain post-reset wait thread.

            begin                                             // Begin read-domain post-reset wait thread.

                repeat (2) @(posedge rd_clk);                  // Allow two normal read-domain clock edges.

            end                                               // End read-domain post-reset wait thread.

        join                                                   // Wait until both domains have resumed normal operation.


        #1;                                                    // Allow nonblocking assignments and combinational status outputs to settle.

    end                                                       // End reset task body.

    endtask                                                   // Finish definition of reset_dut.


    // ========================================================================
    // Wait until READ domain sees data
    // ========================================================================

    task automatic wait_until_not_empty;                      // Define helper that waits for synchronized write progress to reach the read domain.

        int unsigned waited_cycles;                            // Count how many read-domain cycles have been spent waiting.

    begin                                                     // Begin wait helper.

        waited_cycles = 0;                                    // Start the timeout counter at zero.

        while (empty !== 1'b0) begin                          // Continue waiting while the read domain still reports empty or unknown.

            @(posedge rd_clk);                                // Wait one additional read-domain clock edge.

            #1;                                               // Allow registered empty status and combinational outputs to settle.

            waited_cycles++;                                  // Record one additional read-domain wait cycle.

            if (waited_cycles >= MAX_WAIT_CYCLES) begin       // Detect a FIFO that never becomes nonempty.

                $fatal(                                       // Abort instead of hanging the testbench forever.

                    1,                                        // Return a failing simulator status.

                    "Timeout waiting for FIFO to become nonempty" // Explain the failed synchronization expectation.

                );                                            // End timeout diagnostic.

            end                                               // End timeout check.

        end                                                   // Exit loop when empty becomes exactly zero.

    end                                                       // End wait helper body.

    endtask                                                   // Finish wait_until_not_empty task.


    // ========================================================================
    // Wait until READ domain sees EMPTY
    // ========================================================================

    task automatic wait_until_empty;                          // Define helper that waits for the read domain to recognize an empty FIFO.

        int unsigned waited_cycles;                            // Count read-domain cycles spent waiting.

    begin                                                     // Begin wait helper body.

        waited_cycles = 0;                                    // Initialize wait counter.

        while (empty !== 1'b1) begin                          // Continue while the FIFO has not yet registered empty.

            @(posedge rd_clk);                                // Advance one read-domain cycle.

            #1;                                               // Allow empty register/status logic to settle.

            waited_cycles++;                                  // Increment timeout counter.

            if (waited_cycles >= MAX_WAIT_CYCLES) begin       // Detect failure to reach empty within a reasonable time.

                $fatal(                                       // Abort simulation because the expected state was never reached.

                    1,                                        // Return failing simulator status.

                    "Timeout waiting for FIFO to become empty" // Describe the timeout condition.

                );                                            // End fatal diagnostic.

            end                                               // End timeout check.

        end                                                   // Exit when empty is exactly asserted.

    end                                                       // End helper body.

    endtask                                                   // Finish wait_until_empty task.


    // ========================================================================
    // Wait until WRITE domain sees FULL
    // ========================================================================

    task automatic wait_until_full;                           // Define helper that waits for write-domain full detection.

        int unsigned waited_cycles;                            // Count write-domain cycles spent waiting.

    begin                                                     // Begin wait helper body.

        waited_cycles = 0;                                    // Initialize wait counter.

        while (full !== 1'b1) begin                           // Continue while FIFO has not yet registered full.

            @(posedge wr_clk);                                // Advance one write-domain clock cycle.

            #1;                                               // Allow full register/status logic to settle.

            waited_cycles++;                                  // Increment timeout counter.

            if (waited_cycles >= MAX_WAIT_CYCLES) begin       // Detect failure to reach full.

                $fatal(                                       // Abort simulation because full should eventually have asserted.

                    1,                                        // Return failing simulator status.

                    "Timeout waiting for FIFO to become full"  // Describe failed full-state expectation.

                );                                            // End fatal diagnostic.

            end                                               // End timeout check.

        end                                                   // Exit when full is exactly asserted.

    end                                                       // End helper body.

    endtask                                                   // Finish wait_until_full task.


    // ========================================================================
    // Wait until WRITE domain sees available space again
    // ========================================================================

    task automatic wait_until_not_full;                       // Define helper that waits for synchronized read progress to clear full.

        int unsigned waited_cycles;                            // Count write-domain cycles spent waiting.

    begin                                                     // Begin helper body.

        waited_cycles = 0;                                    // Initialize wait counter.

        while (full !== 1'b0) begin                           // Continue while the write domain still considers the FIFO full.

            @(posedge wr_clk);                                // Advance one write-domain cycle.

            #1;                                               // Allow synchronized pointer/status logic to settle.

            waited_cycles++;                                  // Increment timeout counter.

            if (waited_cycles >= MAX_WAIT_CYCLES) begin       // Detect failure to recognize newly freed FIFO capacity.

                $fatal(                                       // Abort because the write domain never observed available space.

                    1,                                        // Return failing simulator status.

                    "Timeout waiting for FIFO to become not-full" // Describe failed synchronization expectation.

                );                                            // End fatal diagnostic.

            end                                               // End timeout check.

        end                                                   // Exit when full becomes exactly zero.

    end                                                       // End helper body.

    endtask                                                   // Finish wait_until_not_full task.


    // ========================================================================
    // Perform one accepted asynchronous FIFO WRITE
    // ========================================================================

    task automatic async_write(                               // Define reusable producer transaction helper.

        input logic [DATA_WIDTH-1:0] data                     // Receive the payload that should be written into the FIFO.

    );                                                        // End task argument declaration.

        int unsigned waited_cycles;                            // Track how long the producer is backpressured by a full FIFO.

    begin                                                     // Begin write transaction body.

        @(negedge wr_clk);                                     // Change producer stimulus away from the write-domain active edge.

        in_data  = data;                                      // Place requested payload on the FIFO input bus.

        in_valid = 1'b1;                                      // Assert producer-valid to request a write.

        waited_cycles = 0;                                    // Initialize backpressure timeout counter.

        while (in_ready !== 1'b1) begin                       // Hold valid/data stable until the FIFO advertises readiness.

            @(negedge wr_clk);                                // Wait one additional write-domain cycle boundary.

            waited_cycles++;                                  // Count one additional blocked producer cycle.

            if (waited_cycles >= MAX_WAIT_CYCLES) begin       // Detect a write that remains blocked unexpectedly long.

                $fatal(                                       // Abort instead of waiting forever.

                    1,                                        // Return failing simulator status.

                    "Timeout waiting for in_ready during async_write" // Explain which transaction helper stalled.

                );                                            // End fatal diagnostic.

            end                                               // End timeout check.

        end                                                   // Exit once in_ready is exactly asserted.

        @(posedge wr_clk);                                     // Successful write handshake occurs on this rising edge.

        #1;                                                    // Allow FIFO write pointer/full state to update.

        @(negedge wr_clk);                                     // Remove producer request away from the active edge.

        in_valid = 1'b0;                                      // Deassert producer-valid after exactly one accepted transaction.

        in_data  = '0;                                        // Clear producer data bus for cleaner waveforms.

    end                                                       // End write transaction body.

    endtask                                                   // Finish async_write task.


    // ========================================================================
    // Perform one accepted asynchronous FIFO READ
    //
    // IMPORTANT:
    //
    // The DUT uses FWFT/show-ahead semantics.
    //
    // Therefore out_data already contains the element being consumed BEFORE
    // the rising rd_clk edge. We capture it before that edge because the read
    // pointer advances on the edge and out_data may then immediately change to
    // the next FIFO element.
    // ========================================================================

    task automatic async_read(                                // Define reusable consumer transaction helper.

        output logic [DATA_WIDTH-1:0] data                    // Return the element consumed from the FIFO.

    );                                                        // End task argument declaration.

        int unsigned waited_cycles;                            // Track how long the consumer waits for valid FIFO data.

    begin                                                     // Begin read transaction body.

        @(negedge rd_clk);                                     // Change consumer-ready away from the read-domain active edge.

        out_ready = 1'b1;                                     // Tell the FIFO that the consumer is ready to accept one item.

        waited_cycles = 0;                                    // Initialize empty-wait timeout counter.

        while (out_valid !== 1'b1) begin                      // Wait until the FIFO advertises a valid head element.

            @(negedge rd_clk);                                // Advance one additional read-domain cycle boundary.

            waited_cycles++;                                  // Count one additional wait cycle.

            if (waited_cycles >= MAX_WAIT_CYCLES) begin       // Detect a read that waits unexpectedly long.

                $fatal(                                       // Abort rather than hanging forever.

                    1,                                        // Return failing simulator status.

                    "Timeout waiting for out_valid during async_read" // Explain which transaction helper stalled.

                );                                            // End fatal diagnostic.

            end                                               // End timeout check.

        end                                                   // Exit once out_valid is exactly asserted.

        data = out_data;                                      // Capture the current FWFT FIFO-head value BEFORE the read pointer advances.

        @(posedge rd_clk);                                     // Successful read handshake occurs on this rising edge.

        #1;                                                    // Allow the read pointer/empty state and show-ahead output to update.

        @(negedge rd_clk);                                     // Change consumer control away from the active read edge.

        out_ready = 1'b0;                                     // Deassert consumer readiness after exactly one accepted read.

    end                                                       // End read transaction body.

    endtask                                                   // Finish async_read task.


    // ========================================================================
    // Attempt an illegal WRITE while FULL
    // ========================================================================

    task automatic attempt_write_while_full(                  // Define helper specifically for overflow-protection testing.

        input logic [DATA_WIDTH-1:0] data                     // Receive a payload that must NOT be accepted.

    );                                                        // End task argument declaration.

    begin                                                     // Begin overflow-attempt helper.

        @(negedge wr_clk);                                     // Apply the blocked write away from the active write edge.

        in_data  = data;                                      // Present a recognizable value that should never enter the FIFO.

        in_valid = 1'b1;                                      // Request a write even though the FIFO is full.

        #1;                                                    // Allow combinational ready logic to settle.

        check(                                                // Verify backpressure before the attempted write clock edge.

            in_ready === 1'b0,                                // Full FIFO must not advertise write readiness.

            "in_ready remains low during full-state write attempt" // Describe the overflow-protection expectation.

        );                                                    // End pre-edge overflow check.

        @(posedge wr_clk);                                     // Allow one write-domain edge where a faulty FIFO might incorrectly accept the value.

        #1;                                                    // Allow full/pointer state to settle.

        check(                                                // Verify full remains asserted after rejected transaction.

            full === 1'b1,                                    // No capacity has been freed, so FIFO should remain full.

            "FIFO remains full after rejected overflow attempt" // Describe expected behavior.

        );                                                    // End full-state check.

        @(negedge wr_clk);                                     // Remove illegal request away from active edge.

        in_valid = 1'b0;                                      // Stop requesting the blocked write.

        in_data  = '0;                                        // Clear input payload after the test.

    end                                                       // End overflow-attempt helper.

    endtask                                                   // Finish attempt_write_while_full task.


    // ========================================================================
    // Attempt an illegal READ while EMPTY
    // ========================================================================

    task automatic attempt_read_while_empty;                  // Define helper specifically for underflow-protection testing.

    begin                                                     // Begin underflow-attempt helper.

        @(negedge rd_clk);                                     // Apply consumer-ready away from active read edge.

        out_ready = 1'b1;                                     // Ask for data despite FIFO currently being empty.

        #1;                                                    // Allow combinational output-valid logic to settle.

        check(                                                // Verify no valid output is advertised.

            out_valid === 1'b0,                               // Empty FIFO must not indicate a legal read transaction.

            "out_valid remains low during empty-state read attempt" // Describe expected underflow protection.

        );                                                    // End pre-edge underflow check.

        @(posedge rd_clk);                                     // Allow one read-domain edge where faulty logic might incorrectly advance.

        #1;                                                    // Allow read-domain state to settle.

        check(                                                // Verify FIFO remains empty after rejected read.

            empty === 1'b1,                                   // No element existed to consume, so empty must remain asserted.

            "FIFO remains empty after rejected underflow attempt" // Describe expected state.

        );                                                    // End empty-state check.

        @(negedge rd_clk);                                     // Remove consumer request away from active edge.

        out_ready = 1'b0;                                     // Stop requesting the illegal read.

    end                                                       // End underflow-attempt helper.

    endtask                                                   // Finish attempt_read_while_empty task.


    // ========================================================================
    // Main directed verification sequence
    // ========================================================================

    initial begin : directed_tests                            // Begin the main directed-test process and give it a descriptive name.

        logic [DATA_WIDTH-1:0] read_data;                     // Temporary variable used to capture data returned by async_read.


        // --------------------------------------------------------------------
        // Initialize testbench-driven controls
        // --------------------------------------------------------------------

        wr_rst_n  = 1'b0;                                     // Begin with write-domain reset asserted.

        rd_rst_n  = 1'b0;                                     // Begin with read-domain reset asserted.

        in_valid  = 1'b0;                                     // Begin with no producer transaction request.

        in_data   = '0;                                       // Begin with zero input data.

        out_ready = 1'b0;                                     // Begin with consumer not requesting data.


        // ====================================================================
        // TEST 1: Dual-domain reset behavior
        // ====================================================================

        $display("");                                         // Print a blank line before the test banner.

        $display("============================================================"); // Print a visual separator.

        $display("TEST 1: DUAL-DOMAIN RESET");                 // Announce the reset test.

        $display("============================================================"); // Print a visual separator.

        reset_dut();                                          // Reset both FIFO domains using their independent clocks.

        check(                                                // Verify write-domain reset leaves FIFO writable.

            full === 1'b0,                                    // A reset FIFO must not begin full.

            "FIFO is not full after reset"                    // Describe the expected write-domain reset condition.

        );                                                    // End full-state reset check.

        check(                                                // Verify write-side ready semantics after reset.

            in_ready === 1'b1,                                // A reset/empty FIFO should immediately accept writes.

            "in_ready is high after reset"                    // Describe expected ready state.

        );                                                    // End ready reset check.

        check(                                                // Verify read-domain reset establishes empty state.

            empty === 1'b1,                                   // A reset FIFO contains no valid logical data.

            "FIFO is empty after reset"                       // Describe expected empty state.

        );                                                    // End empty reset check.

        check(                                                // Verify no read transaction is advertised after reset.

            out_valid === 1'b0,                               // Empty FIFO must not indicate valid output.

            "out_valid is low after reset"                    // Describe expected output-valid state.

        );                                                    // End out-valid reset check.


        // ====================================================================
        // TEST 2: Single write and single read
        // ====================================================================

        $display("");                                         // Separate this test visually from the previous test.

        $display("============================================================"); // Print separator.

        $display("TEST 2: SINGLE WRITE / SINGLE READ");        // Announce basic transfer test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Begin the test from a known empty FIFO state.

        async_write(8'hA5);                                   // Accept one known data value into the write domain.

        wait_until_not_empty();                               // Wait for Gray-pointer synchronization to make the write visible to the read domain.

        check(                                                // Verify the read side now reports valid data.

            out_valid === 1'b1,                               // Nonempty FIFO must advertise a readable item.

            "out_valid eventually asserts after one write crosses CDC" // Describe expected CDC behavior.

        );                                                    // End out-valid check.

        check(                                                // Verify FWFT semantics before any read handshake occurs.

            out_data == 8'hA5,                                // Current output should already contain the oldest written item.

            "FWFT out_data presents 0xA5 before read handshake" // Describe show-ahead data expectation.

        );                                                    // End FWFT check.

        async_read(read_data);                                // Consume the single FIFO item.

        check(                                                // Verify payload integrity.

            read_data == 8'hA5,                               // Consumed value must equal the value written earlier.

            "single async read returns the written value 0xA5" // Describe basic end-to-end transfer expectation.

        );                                                    // End data check.

        wait_until_empty();                                   // Wait for the read domain to register the FIFO empty again.

        check(                                                // Verify no additional output remains.

            out_valid === 1'b0,                               // Empty FIFO must deassert output valid.

            "out_valid deasserts after the only item is consumed" // Describe final single-transfer state.

        );                                                    // End out-valid empty check.


        // ====================================================================
        // TEST 3: FIFO ordering across asynchronous domains
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 3: ASYNCHRONOUS FIFO ORDERING");        // Announce FIFO-order test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Start from a clean empty state.

        async_write(8'h11);                                   // Enqueue first known item.

        async_write(8'h22);                                   // Enqueue second known item.

        async_write(8'h33);                                   // Enqueue third known item.

        async_read(read_data);                                // Consume the oldest available item.

        check(                                                // Verify first-in/first-out ordering.

            read_data == 8'h11,                               // First item out must equal first item written.

            "first asynchronous read returns 0x11"            // Describe ordering expectation.

        );                                                    // End first ordering check.

        async_read(read_data);                                // Consume second item.

        check(                                                // Verify second item ordering.

            read_data == 8'h22,                               // Second item out must equal second item written.

            "second asynchronous read returns 0x22"           // Describe ordering expectation.

        );                                                    // End second ordering check.

        async_read(read_data);                                // Consume third item.

        check(                                                // Verify third item ordering.

            read_data == 8'h33,                               // Third item out must equal third item written.

            "third asynchronous read returns 0x33"            // Describe ordering expectation.

        );                                                    // End third ordering check.

        wait_until_empty();                                   // Wait for empty status to reflect completion of all reads.


        // ====================================================================
        // TEST 4: Fill, FULL detection, and overflow rejection
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 4: FULL / OVERFLOW REJECTION / DRAIN"); // Announce boundary test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Start with an empty FIFO.

        async_write(8'h10);                                   // Fill FIFO entry 0.

        async_write(8'h20);                                   // Fill FIFO entry 1.

        async_write(8'h30);                                   // Fill FIFO entry 2.

        async_write(8'h40);                                   // Fill FIFO entry 3 and reach configured DEPTH=4 capacity.

        wait_until_full();                                    // Wait until write-domain full logic registers the full condition.

        check(                                                // Verify full flag.

            full === 1'b1,                                    // FIFO must report no remaining write capacity.

            "FIFO reaches full after DEPTH accepted writes"    // Describe full-state expectation.

        );                                                    // End full check.

        check(                                                // Verify write backpressure.

            in_ready === 1'b0,                                // Full FIFO must refuse another input item.

            "in_ready deasserts while FIFO is full"           // Describe write-interface expectation.

        );                                                    // End ready/full check.

        attempt_write_while_full(8'hFF);                      // Attempt to inject a recognizable value that must be rejected.

        async_read(read_data);                                // Drain first legitimate item.

        check(read_data == 8'h10, "drain entry 1 remains 0x10 after overflow attempt"); // Verify overflow attempt did not corrupt oldest data.

        async_read(read_data);                                // Drain second legitimate item.

        check(read_data == 8'h20, "drain entry 2 remains 0x20 after overflow attempt"); // Verify second stored element.

        async_read(read_data);                                // Drain third legitimate item.

        check(read_data == 8'h30, "drain entry 3 remains 0x30 after overflow attempt"); // Verify third stored element.

        async_read(read_data);                                // Drain fourth legitimate item.

        check(read_data == 8'h40, "drain entry 4 remains 0x40 after overflow attempt"); // Verify final legitimate element and absence of 0xFF.

        wait_until_empty();                                   // Wait for read-domain empty recognition.

        wait_until_not_full();                                // Wait for synchronized read-pointer progress to free write-domain capacity.

        check(                                                // Verify remote read progress eventually reaches write domain.

            in_ready === 1'b1,                                // Drained FIFO should again accept writes.

            "write domain eventually recognizes freed capacity" // Describe CDC deassertion of full.

        );                                                    // End full-clear check.


        // ====================================================================
        // TEST 5: Underflow rejection
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 5: EMPTY / UNDERFLOW REJECTION");       // Announce underflow test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Ensure FIFO is truly empty.

        attempt_read_while_empty();                           // Request a read despite empty state and verify it is rejected.

        async_write(8'h5A);                                   // Write a known value after the illegal read attempt.

        async_read(read_data);                                // Read that value normally.

        check(                                                // Verify illegal underflow did not advance/corrupt read state.

            read_data == 8'h5A,                               // Correct first legal value must still emerge.

            "underflow attempt does not corrupt subsequent FIFO data" // Describe underflow-safety requirement.

        );                                                    // End underflow-integrity check.

        wait_until_empty();                                   // Return to empty state.


        // ====================================================================
        // TEST 6: Consumer backpressure and FWFT stability
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 6: READ-SIDE BACKPRESSURE / FWFT STABILITY"); // Announce stalled-consumer test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Begin with clean FIFO state.

        async_write(8'hD1);                                   // Enqueue first item.

        async_write(8'hD2);                                   // Enqueue second item behind the first.

        wait_until_not_empty();                               // Wait until read side recognizes available data.

        out_ready = 1'b0;                                     // Explicitly hold consumer stalled.

        repeat (4) begin                                      // Observe the FIFO head across four read-domain clock cycles.

            @(posedge rd_clk);                                // Advance one read-domain clock without consuming the item.

            #1;                                               // Allow any status logic to settle.

            check(out_valid === 1'b1, "out_valid remains asserted while consumer stalls"); // Verify valid persists under backpressure.

            check(out_data == 8'hD1, "FWFT head data remains stable while consumer stalls"); // Verify head does not change without read_fire.

        end                                                   // End repeated stall-stability checks.

        async_read(read_data);                                // Finally allow consumption of the stalled head element.

        check(read_data == 8'hD1, "first stalled FIFO element is consumed correctly"); // Verify held element survives backpressure.

        async_read(read_data);                                // Consume the second queued element.

        check(read_data == 8'hD2, "second FIFO element follows correctly after stall"); // Verify ordering remains intact.

        wait_until_empty();                                   // Confirm FIFO drains normally after the stall.


        // ====================================================================
        // TEST 7: Sustained concurrent asynchronous traffic
        //
        // The writer is clocked faster than the reader in this testbench.
        //
        // The FIFO is intentionally only four entries deep, so sustained
        // traffic should naturally exercise:
        //
        //   - full/backpressure
        //   - empty transitions
        //   - simultaneous independent-domain activity
        //   - multiple pointer wraps
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 7: SUSTAINED CONCURRENT ASYNCHRONOUS TRAFFIC"); // Announce concurrent stress test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Start concurrent test from empty FIFO.

        fork                                                   // Run producer and consumer independently at the same time.

            begin : producer_thread                            // Begin producer-side concurrent thread.

                integer i;                                     // Define producer loop index local to this thread.

                for (i = 0; i < 12; i = i + 1) begin          // Generate twelve writes, three times the physical FIFO depth.

                    async_write(DATA_WIDTH'(8'h80 + i));        // Write ordered values 0x80 through 0x8B, blocking automatically when full.

                end                                            // End producer transaction loop.

            end                                                // End producer thread.


            begin : consumer_thread                            // Begin consumer-side concurrent thread.

                integer j;                                     // Define consumer loop index local to this thread.

                logic [DATA_WIDTH-1:0] concurrent_read_data;   // Hold each value returned by the FIFO during concurrent operation.

                repeat (2) @(posedge rd_clk);                  // Delay consumption slightly so the producer can build FIFO occupancy.

                for (j = 0; j < 12; j = j + 1) begin          // Consume exactly the twelve values produced by the writer.

                    async_read(concurrent_read_data);           // Wait for and consume the next available FIFO item.

                    check(                                     // Compare every consumed item against its expected ordered value.

                        concurrent_read_data == DATA_WIDTH'(8'h80 + j), // Require strict FIFO ordering despite unrelated clocks and backpressure.

                        $sformatf(                              // Generate a descriptive message containing the current transaction index.

                            "concurrent transaction %0d preserves FIFO ordering", // State what behavior is being verified.

                            j                                   // Insert the current consumer transaction number.

                        )                                      // End formatted check description.

                    );                                         // End concurrent-data check.

                end                                            // End consumer transaction loop.

            end                                                // End consumer thread.

        join                                                   // Wait until both producer and consumer threads finish all twelve transactions.

        wait_until_empty();                                   // Ensure all data has propagated and the read domain sees the FIFO empty.

        wait_until_not_full();                                // Ensure read-pointer progress has propagated back to the write domain.

        check(empty === 1'b1, "FIFO is empty after concurrent traffic test"); // Verify final read-domain state.

        check(full === 1'b0, "FIFO is not full after concurrent traffic test"); // Verify final write-domain state.


        // ====================================================================
        // TEST 8: Repeated explicit pointer wraparound
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 8: REPEATED POINTER WRAPAROUND");       // Announce repeated wraparound test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Return FIFO to known zero-pointer state.

        for (int k = 0; k < 16; k = k + 1) begin              // Execute sixteen transactions, four times the FIFO capacity.

            async_write(DATA_WIDTH'(k));                       // Write a value whose expected result is obvious from the iteration number.

            async_read(read_data);                             // Consume that value after it crosses into the read domain.

            check(                                            // Verify data survives every repeated pointer wrap.

                read_data == DATA_WIDTH'(k),                   // Require returned value to equal the value written this iteration.

                $sformatf(                                     // Generate a descriptive result message.

                    "repeated wraparound transaction %0d correct", // Identify the wraparound iteration.

                    k                                          // Insert current transaction number.

                )                                             // End formatted description.

            );                                                // End wraparound data check.

        end                                                   // End sixteen-transaction wraparound loop.

        wait_until_empty();                                   // Ensure all final data has been consumed.


        // ====================================================================
        // TEST 9: Reset recovery from partially occupied FIFO
        // ====================================================================

        $display("");                                         // Print blank separator.

        $display("============================================================"); // Print separator.

        $display("TEST 9: RESET RECOVERY FROM PARTIAL OCCUPANCY"); // Announce reset-recovery test.

        $display("============================================================"); // Print separator.

        reset_dut();                                          // Start from an empty state.

        async_write(8'hAA);                                   // Store first pre-reset item.

        async_write(8'hBB);                                   // Store second pre-reset item.

        wait_until_not_empty();                               // Confirm the read domain has observed the stored data.

        check(out_valid === 1'b1, "FIFO contains valid data before reset recovery test"); // Verify test setup created partial occupancy.

        reset_dut();                                          // Reset both domains, intentionally invalidating previously stored contents.

        check(full === 1'b0, "full clears after dual-domain reset"); // Verify write state returns to reset condition.

        check(in_ready === 1'b1, "in_ready returns high after dual-domain reset"); // Verify producer can restart.

        check(empty === 1'b1, "empty asserts after dual-domain reset"); // Verify read state returns to empty.

        check(out_valid === 1'b0, "out_valid clears after dual-domain reset"); // Verify stale physical memory contents are not logically exposed.


        // ====================================================================
        // Final directed-test summary
        // ====================================================================

        $display("");                                         // Print blank line before summary.

        $display("============================================================"); // Print summary separator.

        $display("ASYNC FIFO DIRECTED TEST SUMMARY");          // Announce directed-test summary.

        $display("============================================================"); // Print summary separator.

        $display("Checks executed : %0d", test_count);         // Report total number of self-checking conditions performed.

        $display("Errors detected : %0d", error_count);        // Report total number of failed conditions.

        $display("============================================================"); // Close summary table.


        if (error_count == 0) begin                           // Enter success path only if every directed check passed.

            $display("");                                     // Print blank line before PASS banner.

            $display("============================================================"); // Print PASS separator.

            $display("ALL DIRECTED ASYNC FIFO CHECKS PASSED"); // Announce successful directed verification.

            $display("============================================================"); // Print PASS separator.

        end else begin                                        // Enter failure path when one or more checks failed.

            $display("");                                     // Print blank line before failure banner.

            $display("============================================================"); // Print failure separator.

            $display("ASYNC FIFO DIRECTED TESTS FAILED");      // Announce unsuccessful directed verification.

            $display("============================================================"); // Print failure separator.

            $fatal(                                           // Terminate simulation with failure status.

                1,                                            // Use a nonzero simulator return code.

                "%0d directed async FIFO checks failed",       // Report number of failed checks.

                error_count                                   // Insert accumulated failure count.

            );                                                // End fatal diagnostic.

        end                                                   // End pass/fail branch.


        $finish;                                              // Terminate successful simulation cleanly.

    end                                                       // End main directed test sequence.


endmodule                                                     // End tb_fifo_async testbench module.


`default_nettype wire                                         // Restore ordinary implicit-net behavior for any source compiled after this testbench.
