`timescale 1ns/1ps                       // Define simulation time unit as 1 ns and time precision as 1 ps.

module tb_fifo_sync;                     // Begin the top-level testbench module for fifo_sync.

    // ============================================================
    // Parameters
    // ============================================================

    localparam int unsigned DATA_WIDTH = 8;             // Test this FIFO using 8-bit-wide data words.
    localparam int unsigned DEPTH      = 4;             // Test this FIFO using four storage locations.
    localparam int unsigned COUNT_WIDTH = $clog2(DEPTH + 1); // Width needed to represent occupancy values 0 through DEPTH.


    // ============================================================
    // DUT signals
    // ============================================================

    logic clk;                             // Clock signal driven by the testbench.
    logic rst_n;                           // Active-low synchronous reset signal.

    logic                  in_valid;       // Producer asserts this when in_data contains a valid item.
    logic                  in_ready;       // FIFO asserts this when it can accept a write.
    logic [DATA_WIDTH-1:0] in_data;        // Data presented to the FIFO input.

    logic                  out_valid;      // FIFO asserts this when valid output data is available.
    logic                  out_ready;      // Consumer/testbench asserts this when ready to consume data.
    logic [DATA_WIDTH-1:0] out_data;       // Data presented by the FIFO output.

    logic                   full;          // Indicates that all FIFO storage entries are occupied.
    logic                   empty;         // Indicates that no valid FIFO entries are stored.
    logic [COUNT_WIDTH-1:0] occupancy;     // Indicates how many entries are currently stored.


    // ============================================================
    // Testbench bookkeeping
    // ============================================================

    int error_count = 0;                   // Counts failed checks during the simulation.
    int test_count  = 0;                   // Counts the total number of checks executed.


    // ============================================================
    // DUT instantiation
    // ============================================================

    fifo_sync #(                           // Instantiate the fifo_sync RTL module.
        .DATA_WIDTH(DATA_WIDTH),           // Override the DUT DATA_WIDTH parameter with this testbench value.
        .DEPTH     (DEPTH)                 // Override the DUT DEPTH parameter with this testbench value.
    ) dut (                                // Name this particular DUT instance "dut".
        .clk       (clk),                  // Connect testbench clock to DUT clock.
        .rst_n     (rst_n),                // Connect testbench reset to DUT reset.

        .in_valid  (in_valid),             // Connect write-valid handshake signal.
        .in_ready  (in_ready),             // Connect write-ready handshake signal.
        .in_data   (in_data),              // Connect FIFO write-data bus.

        .out_valid (out_valid),            // Connect read-valid handshake signal.
        .out_ready (out_ready),            // Connect read-ready handshake signal.
        .out_data  (out_data),             // Connect FIFO read-data bus.

        .full      (full),                  // Connect FIFO full-status output.
        .empty     (empty),                 // Connect FIFO empty-status output.
        .occupancy (occupancy)              // Connect FIFO occupancy-count output.
    );                                     // End DUT instantiation.


    // ============================================================
    // Clock generation
    //
    // 10 ns period = 100 MHz
    // ============================================================

    initial begin                           // Run this block once at time zero.
        clk = 1'b0;                         // Initialize the clock low.
    end                                    // End one-time clock initialization.

    always #5 clk = ~clk;                  // Toggle clock every 5 ns, giving a 10 ns / 100 MHz period.


    // ============================================================
    // Generic check task
    // ============================================================

    task automatic check(                  // Define a reusable automatic task for self-checking results.
        input logic condition,             // Boolean condition that represents whether the test passed.
        input string message               // Human-readable description of the check.
    );                                     // End task argument declaration.
    begin                                  // Begin task body.

        test_count++;                      // Increment total number of checks performed.

        if (!condition) begin              // Enter failure path when the supplied condition is false.
            $error("FAIL: %s", message);    // Print a simulator error message describing the failure.
            error_count++;                 // Increment accumulated failure count.
        end                                // End failure branch.
        else begin                         // Enter success path when the supplied condition is true.
            $display("PASS: %s", message);  // Print a readable PASS message.
        end                                // End success branch.

    end                                    // End task body.
    endtask                                // Finish definition of check task.


    // ============================================================
    // Reset DUT
    // ============================================================

    task automatic reset_dut;              // Define reusable task that resets the FIFO.
    begin                                  // Begin reset task body.

        rst_n     = 1'b0;                  // Assert active-low reset.
        in_valid  = 1'b0;                  // Ensure producer is not requesting writes during reset.
        out_ready = 1'b0;                  // Ensure consumer is not requesting reads during reset.
        in_data   = '0;                    // Clear input-data bus to all zeros.

        repeat (2) @(posedge clk);          // Keep reset asserted across two rising clock edges.

        rst_n = 1'b1;                      // Deassert reset.

        @(posedge clk);                    // Wait one additional rising edge for normal operation to resume.
        #1;                                // Wait 1 ns so DUT nonblocking assignments settle before checking state.

    end                                    // End reset task body.
    endtask                                // Finish reset_dut task.


    // ============================================================
    // Write one FIFO entry
    //
    // This task waits until the FIFO indicates that it can
    // accept a write, then performs exactly one transaction.
    // ============================================================

    task automatic fifo_write(             // Define reusable task that performs one FIFO write.
        input logic [DATA_WIDTH-1:0] data   // Data value that should be written into the FIFO.
    );                                     // End task argument list.
    begin                                  // Begin write task body.

        @(negedge clk);                    // Change stimulus on falling edge to avoid racing DUT's rising-edge logic.

        in_data  = data;                   // Place requested data value onto FIFO input bus.
        in_valid = 1'b1;                   // Assert valid to request a write.

        while (!in_ready) begin            // If FIFO cannot currently accept data, wait.
            @(negedge clk);                // Recheck readiness on successive falling edges.
        end                                // Exit loop once DUT asserts in_ready.

        @(posedge clk);                    // Write transaction is accepted on this rising edge.

        @(negedge clk);                    // Wait until falling edge before changing transaction inputs.
        in_valid = 1'b0;                   // Deassert write request so only one transaction occurs.
        in_data  = '0;                     // Clear input bus after transaction for cleaner waveforms.

    end                                    // End write task body.
    endtask                                // Finish fifo_write task.


    // ============================================================
    // Read one FIFO entry
    //
    // Because fifo_sync uses a registered read output, out_data
    // is sampled after the rising edge that accepts the read.
    // ============================================================

    task automatic fifo_read(              // Define reusable task that performs one FIFO read.
        output logic [DATA_WIDTH-1:0] data  // Return the value read from the FIFO to the caller.
    );                                     // End task argument declaration.
    begin                                  // Begin read task body.

        @(negedge clk);                    // Drive out_ready on falling edge to avoid races.

        out_ready = 1'b1;                  // Indicate that the consumer is ready to accept output data.

        while (!out_valid) begin           // Wait until FIFO contains valid output data.
            @(negedge clk);                // Recheck out_valid on successive falling edges.
        end                                // Exit once DUT asserts out_valid.

        @(posedge clk);                    // Read transaction is accepted on this rising edge.
        #1;                                // Allow registered out_data to update after the rising edge.

        data = out_data;                   // Copy the DUT output value into the task's output argument.

        @(negedge clk);                    // Wait until falling edge before removing read request.
        out_ready = 1'b0;                  // Deassert consumer readiness to finish the single read.

    end                                    // End read task body.
    endtask                                // Finish fifo_read task.


    // ============================================================
    // Main directed test sequence
    // ============================================================

    initial begin : directed_tests         // Begin the main test sequence and give the block a descriptive name.

        logic [DATA_WIDTH-1:0] read_data;  // Temporary variable used to store values returned from fifo_read().

        rst_n     = 1'b1;                  // Give reset a known inactive value before reset_dut() explicitly asserts it.
        in_valid  = 1'b0;                  // Start with no write request.
        in_data   = '0;                    // Start with zeroed write-data bus.
        out_ready = 1'b0;                  // Start with no read request.


        // ========================================================
        // TEST 1: Reset
        // ========================================================

        $display("");                                      // Print blank line to improve console readability.
        $display("========================================"); // Print visual separator.
        $display("TEST 1: RESET");                         // Print current test name.
        $display("========================================"); // Print visual separator.

        reset_dut();                                       // Reset DUT to its defined initial state.

        check(                                             // Verify empty status after reset.
            empty === 1'b1,                                // FIFO must report empty after reset.
            "FIFO is empty after reset"                    // Message printed for this check.
        );                                                 // End reset-empty check.

        check(                                             // Verify full status after reset.
            full === 1'b0,                                 // FIFO must not report full after reset.
            "FIFO is not full after reset"                 // Message printed for this check.
        );                                                 // End reset-full check.

        check(                                             // Verify occupancy after reset.
            occupancy == 0,                                // No entries should be present.
            "Occupancy is zero after reset"                // Message printed for this check.
        );                                                 // End reset-occupancy check.

        check(                                             // Verify output-valid after reset.
            out_valid === 1'b0,                            // Empty FIFO must not claim valid output data.
            "out_valid is low after reset"                 // Message printed for this check.
        );                                                 // End reset-out_valid check.

        check(                                             // Verify input-ready after reset.
            in_ready === 1'b1,                             // Empty FIFO should immediately be able to accept a write.
            "in_ready is high after reset"                 // Message printed for this check.
        );                                                 // End reset-in_ready check.


        // ========================================================
        // TEST 2: Single write
        // ========================================================

        $display("");                                      // Separate this test visually from the previous one.
        $display("========================================"); // Print separator.
        $display("TEST 2: SINGLE WRITE");                  // Print current test name.
        $display("========================================"); // Print separator.

        fifo_write(8'hA5);                                 // Write hexadecimal value A5 into the FIFO.

        #1;                                                // Allow combinational outputs such as empty/out_valid to settle.

        check(                                             // Check occupancy after one successful write.
            occupancy == 1,                                // Exactly one entry should now be stored.
            "Occupancy becomes 1 after one write"          // Description of the expected result.
        );                                                 // End occupancy check.

        check(                                             // Check FIFO empty state.
            empty === 1'b0,                                // FIFO should no longer report empty.
            "FIFO is not empty after one write"            // Description of expected result.
        );                                                 // End empty check.

        check(                                             // Check output-valid state.
            out_valid === 1'b1,                            // One stored item means valid output is available.
            "out_valid is asserted when data is available" // Description of expected result.
        );                                                 // End out_valid check.


        // ========================================================
        // TEST 3: Single read
        // ========================================================

        $display("");                                      // Print blank separator line.
        $display("========================================"); // Print visual separator.
        $display("TEST 3: SINGLE READ");                   // Print current test name.
        $display("========================================"); // Print visual separator.

        fifo_read(read_data);                              // Read the one stored entry from the FIFO.

        check(                                             // Verify returned data.
            read_data == 8'hA5,                            // Data read must match data previously written.
            "Read data matches written data"               // Description of this data-integrity check.
        );                                                 // End data check.

        check(                                             // Verify occupancy after read.
            occupancy == 0,                                // FIFO should contain no entries after removing the only item.
            "Occupancy returns to zero after read"         // Description of expected result.
        );                                                 // End occupancy check.

        check(                                             // Verify empty status after read.
            empty === 1'b1,                                // FIFO should again be empty.
            "FIFO becomes empty after read"                // Description of expected result.
        );                                                 // End empty check.


        // ========================================================
        // TEST 4: FIFO ordering
        // ========================================================

        $display("");                                      // Print blank line.
        $display("========================================"); // Print separator.
        $display("TEST 4: FIFO ORDERING");                 // Print current test name.
        $display("========================================"); // Print separator.

        fifo_write(8'h11);                                 // Enqueue first test value.
        fifo_write(8'h22);                                 // Enqueue second test value.
        fifo_write(8'h33);                                 // Enqueue third test value.

        check(                                             // Verify number of stored entries.
            occupancy == 3,                                // Three successful writes should produce occupancy 3.
            "Occupancy is 3 after three writes"            // Description of occupancy expectation.
        );                                                 // End occupancy check.

        fifo_read(read_data);                              // Dequeue first stored entry.

        check(                                             // Verify first-dequeued value.
            read_data == 8'h11,                            // FIFO must return oldest entry first.
            "First value read is 0x11"                     // Description of FIFO-order expectation.
        );                                                 // End first read check.

        fifo_read(read_data);                              // Dequeue second stored entry.

        check(                                             // Verify second-dequeued value.
            read_data == 8'h22,                            // Second-written value must be second out.
            "Second value read is 0x22"                    // Description of FIFO-order expectation.
        );                                                 // End second read check.

        fifo_read(read_data);                              // Dequeue third stored entry.

        check(                                             // Verify third-dequeued value.
            read_data == 8'h33,                            // Third-written value must be third out.
            "Third value read is 0x33"                     // Description of FIFO-order expectation.
        );                                                 // End third read check.

        check(                                             // Verify final empty state.
            empty === 1'b1,                                // Removing all three values should empty the FIFO.
            "FIFO empty after ordered reads"               // Description of expected final state.
        );                                                 // End empty check.


        // ========================================================
        // TEST 5: Fill FIFO
        // ========================================================

        $display("");                                      // Add blank line before new test.
        $display("========================================"); // Print separator.
        $display("TEST 5: FILL FIFO");                     // Print test title.
        $display("========================================"); // Print separator.

        fifo_write(8'h10);                                 // Store first of four entries.
        fifo_write(8'h20);                                 // Store second of four entries.
        fifo_write(8'h30);                                 // Store third of four entries.
        fifo_write(8'h40);                                 // Store fourth entry, filling DEPTH=4 FIFO.

        #1;                                                // Allow status outputs to settle after final write.

        check(                                             // Verify occupancy reached maximum capacity.
            occupancy == DEPTH,                            // Number of stored entries must equal configured depth.
            "Occupancy equals DEPTH when FIFO is full"     // Describe expected result.
        );                                                 // End full-occupancy check.

        check(                                             // Verify full signal.
            full === 1'b1,                                 // FIFO must report full at maximum occupancy.
            "full is asserted"                             // Describe expected result.
        );                                                 // End full check.

        check(                                             // Verify write-backpressure behavior.
            in_ready === 1'b0,                             // FIFO must reject further writes while full.
            "in_ready is deasserted while full"            // Describe expected result.
        );                                                 // End in_ready check.

        check(                                             // Verify full and empty are not simultaneously asserted.
            empty === 1'b0,                                // A full FIFO obviously contains valid data.
            "Full FIFO is not empty"                       // Describe expected result.
        );                                                 // End empty check.


        // ========================================================
        // TEST 6: Overflow attempt
        // ========================================================

        $display("");                                      // Print blank line.
        $display("========================================"); // Print separator.
        $display("TEST 6: OVERFLOW REJECTION");            // Print current test title.
        $display("========================================"); // Print separator.

        @(negedge clk);                                    // Change producer inputs away from active clock edge.

        in_data  = 8'hFF;                                  // Present data that should NOT be accepted.
        in_valid = 1'b1;                                   // Request a write despite FIFO being full.

        @(posedge clk);                                    // Give DUT one active edge at which it could incorrectly accept write.
        #1;                                                // Allow state/status outputs to settle.

        check(                                             // Verify write was blocked.
            in_ready === 1'b0,                             // DUT must continue advertising not-ready while full.
            "FIFO rejects write request while full"        // Describe expected protection behavior.
        );                                                 // End write-rejection check.

        check(                                             // Verify no overflow occurred.
            occupancy == DEPTH,                            // Occupancy must remain at DEPTH rather than increasing.
            "Occupancy does not increase beyond DEPTH"     // Describe expected safety behavior.
        );                                                 // End occupancy-overflow check.

        @(negedge clk);                                    // Wait for safe stimulus-change edge.

        in_valid = 1'b0;                                   // Remove invalid overflow write request.
        in_data  = '0;                                     // Clear producer data bus.


        // ========================================================
        // TEST 7: Drain FIFO
        // ========================================================

        $display("");                                      // Print blank separator.
        $display("========================================"); // Print separator.
        $display("TEST 7: DRAIN FIFO");                    // Print current test title.
        $display("========================================"); // Print separator.

        fifo_read(read_data);                              // Remove first stored entry.

        check(                                             // Verify first drained value.
            read_data == 8'h10,                            // FIFO should return first written value.
            "Drain entry 1 correct"                        // Describe expected result.
        );                                                 // End first drain check.

        fifo_read(read_data);                              // Remove second stored entry.

        check(                                             // Verify second drained value.
            read_data == 8'h20,                            // FIFO ordering must still hold.
            "Drain entry 2 correct"                        // Describe expected result.
        );                                                 // End second drain check.

        fifo_read(read_data);                              // Remove third stored entry.

        check(                                             // Verify third drained value.
            read_data == 8'h30,                            // Third enqueued value must be third out.
            "Drain entry 3 correct"                        // Describe expected result.
        );                                                 // End third drain check.

        fifo_read(read_data);                              // Remove fourth/final stored entry.

        check(                                             // Verify final drained value.
            read_data == 8'h40,                            // Last remaining item must be returned.
            "Drain entry 4 correct"                        // Describe expected result.
        );                                                 // End fourth drain check.

        check(                                             // Verify occupancy after complete drain.
            occupancy == 0,                                // All entries have been consumed.
            "Occupancy zero after drain"                   // Describe expected result.
        );                                                 // End occupancy check.

        check(                                             // Verify empty status after complete drain.
            empty === 1'b1,                                // FIFO must report no remaining data.
            "empty asserted after drain"                   // Describe expected result.
        );                                                 // End empty check.


        // ========================================================
        // TEST 8: Underflow attempt
        // ========================================================

        $display("");                                      // Print blank line.
        $display("========================================"); // Print separator.
        $display("TEST 8: UNDERFLOW REJECTION");           // Print current test title.
        $display("========================================"); // Print separator.

        @(negedge clk);                                    // Change consumer request on falling edge.

        out_ready = 1'b1;                                  // Request data even though FIFO is empty.

        @(posedge clk);                                    // Give DUT active edge where incorrect underflow might occur.
        #1;                                                // Let sequential/combinational behavior settle.

        check(                                             // Verify DUT correctly reports no valid output.
            out_valid === 1'b0,                            // Empty FIFO must not assert output-valid.
            "FIFO does not produce valid read while empty" // Describe expected underflow behavior.
        );                                                 // End out_valid check.

        check(                                             // Verify occupancy remains valid.
            occupancy == 0,                                // Read request on empty FIFO must not decrement occupancy.
            "Occupancy remains zero after underflow attempt" // Describe expected protection behavior.
        );                                                 // End occupancy check.

        @(negedge clk);                                    // Wait for safe stimulus edge.

        out_ready = 1'b0;                                  // Remove read request.


        // ========================================================
        // TEST 9: Simultaneous read/write
        // ========================================================

        $display("");                                      // Print blank line.
        $display("========================================"); // Print separator.
        $display("TEST 9: SIMULTANEOUS READ/WRITE");       // Print current test title.
        $display("========================================"); // Print separator.

        fifo_write(8'h55);                                 // Seed FIFO with one entry to make simultaneous read/write possible.

        check(                                             // Verify seed entry exists.
            occupancy == 1,                                // FIFO should contain exactly one element.
            "FIFO contains one entry before simultaneous operation" // Describe setup expectation.
        );                                                 // End setup check.

        @(negedge clk);                                    // Drive simultaneous handshake controls on falling edge.

        in_valid  = 1'b1;                                  // Request a new write.
        in_data   = 8'h66;                                 // Present replacement/new value.
        out_ready = 1'b1;                                  // Simultaneously request a read.

        @(posedge clk);                                    // Both read and write should fire together here.
        #1;                                                // Allow registered read output and occupancy to update.

        check(                                             // Verify value removed from FIFO.
            out_data == 8'h55,                             // Oldest preexisting entry should be returned.
            "Simultaneous operation reads oldest entry"    // Describe expected FIFO behavior.
        );                                                 // End simultaneous-read data check.

        check(                                             // Verify occupancy remains constant.
            occupancy == 1,                                // One element removed + one inserted = unchanged occupancy.
            "Occupancy unchanged during simultaneous read/write" // Describe expected count behavior.
        );                                                 // End simultaneous occupancy check.

        @(negedge clk);                                    // Safely remove simultaneous transaction requests.

        in_valid  = 1'b0;                                  // Stop write request.
        in_data   = '0;                                    // Clear write-data bus.
        out_ready = 1'b0;                                  // Stop read request.

        fifo_read(read_data);                              // Read the value written during simultaneous operation.

        check(                                             // Verify new value remained in FIFO.
            read_data == 8'h66,                            // Newly written value should now be the oldest entry.
            "Simultaneously written entry remains in FIFO" // Describe expected result.
        );                                                 // End replacement-value check.

        check(                                             // Verify FIFO became empty.
            empty === 1'b1,                                // Reading the remaining entry should empty FIFO.
            "FIFO empty after reading simultaneous-write entry" // Describe expected result.
        );                                                 // End empty check.


        // ========================================================
        // TEST 10: Pointer wraparound
        // ========================================================

        $display("");                                      // Print blank line.
        $display("========================================"); // Print separator.
        $display("TEST 10: POINTER WRAPAROUND");           // Print test title.
        $display("========================================"); // Print separator.

        fifo_write(8'h01);                                 // Write first value into current write-pointer location.
        fifo_write(8'h02);                                 // Advance and write second value.
        fifo_write(8'h03);                                 // Advance and write third value.

        fifo_read(read_data);                              // Remove first entry, advancing read pointer.

        check(                                             // Verify first read.
            read_data == 8'h01,                            // Oldest entry must be 0x01.
            "Wrap test first read correct"                 // Describe expected result.
        );                                                 // End first wrap read check.

        fifo_read(read_data);                              // Remove second entry, further advancing read pointer.

        check(                                             // Verify second read.
            read_data == 8'h02,                            // Second-oldest entry must be 0x02.
            "Wrap test second read correct"                // Describe expected result.
        );                                                 // End second wrap read check.

        fifo_write(8'h04);                                 // Write another entry, causing pointer movement toward wrap.
        fifo_write(8'h05);                                 // Write again, reusing an earlier physical memory location after wrap.

        check(                                             // Verify FIFO still operates correctly around pointer wrap.
            full === 1'b0,                                 // Current occupancy should not indicate full.
            "FIFO remains operational after pointer wrap"  // Describe expected result.
        );                                                 // End operational check.

        fifo_read(read_data);                              // Read oldest remaining entry.

        check(                                             // Verify ordering across wrap boundary.
            read_data == 8'h03,                            // 0x03 must still precede subsequently written 0x04/0x05.
            "Ordering preserved across pointer wrap: 0x03" // Describe expected result.
        );                                                 // End first post-wrap read check.

        fifo_read(read_data);                              // Read next entry.

        check(                                             // Verify next ordered value.
            read_data == 8'h04,                            // 0x04 must follow 0x03.
            "Ordering preserved across pointer wrap: 0x04" // Describe expected result.
        );                                                 // End second post-wrap read check.

        fifo_read(read_data);                              // Read final entry.

        check(                                             // Verify final ordered value.
            read_data == 8'h05,                            // 0x05 must be last.
            "Ordering preserved across pointer wrap: 0x05" // Describe expected result.
        );                                                 // End third post-wrap read check.

        check(                                             // Verify FIFO empty after all wrapped transactions.
            empty === 1'b1,                                // No items should remain.
            "FIFO empty after wraparound test"             // Describe expected result.
        );                                                 // End final empty check.


        // ========================================================
        // TEST 11: Repeated wraparound
        // ========================================================

        $display("");                                      // Print blank line.
        $display("========================================"); // Print separator.
        $display("TEST 11: REPEATED WRAPAROUND");          // Print current test title.
        $display("========================================"); // Print separator.

        for (int i = 0; i < 16; i++) begin               // Repeat enough write/read cycles to wrap pointers many times.

            fifo_write(DATA_WIDTH'(i));                    // Cast loop index to FIFO data width and write it.

            fifo_read(read_data);                          // Immediately read the value back.

            check(                                         // Verify each round-trip transaction.
                read_data == DATA_WIDTH'(i),               // Read value must equal value just written.
                $sformatf(                                 // Build a formatted message containing loop index.
                    "Repeated wraparound transaction %0d correct", // Message format string.
                    i                                      // Substitute current iteration number into message.
                )                                         // End formatted string construction.
            );                                             // End repeated-wraparound check.

        end                                                // Finish sixteen iterations.

        check(                                             // Verify final occupancy.
            occupancy == 0,                                // Every write was paired with a read.
            "Occupancy zero after repeated wraparound"     // Describe expected result.
        );                                                 // End occupancy check.

        check(                                             // Verify final empty status.
            empty === 1'b1,                                // No entries should remain after paired transactions.
            "FIFO empty after repeated wraparound"         // Describe expected result.
        );                                                 // End empty check.


        // ========================================================
        // Final summary
        // ========================================================

        $display("");                                      // Print blank line before summary.
        $display("========================================"); // Print summary separator.
        $display("DIRECTED TEST SUMMARY");                 // Print summary heading.
        $display("========================================"); // Print summary separator.

        $display("Checks executed : %0d", test_count);     // Report number of self-checking conditions executed.
        $display("Errors detected : %0d", error_count);    // Report number of failed conditions.

        if (error_count == 0) begin                       // Choose success summary when no failures occurred.

            $display("");                                  // Print blank line.
            $display("========================================"); // Print success separator.
            $display("ALL DIRECTED FIFO TESTS PASSED");    // Announce complete directed-test success.
            $display("========================================"); // Print success separator.

        end                                                // End success branch.
        else begin                                         // Enter failure branch if one or more checks failed.

            $display("");                                  // Print blank line.
            $display("========================================"); // Print failure separator.
            $display("DIRECTED FIFO TESTS FAILED");        // Announce directed-test failure.
            $display("========================================"); // Print failure separator.

            $fatal(                                        // Terminate simulation with failure status.
                1,                                         // Nonzero simulator exit/fatal code.
                "%0d directed checks failed",              // Format string describing total number of failures.
                error_count                                // Value substituted into the format string.
            );                                             // End fatal call.

        end                                                // End failure branch.

        $finish;                                           // Cleanly terminate simulation after all tests pass.

    end                                                    // End main directed-test initial block.

endmodule                                                  // End tb_fifo_sync testbench module.