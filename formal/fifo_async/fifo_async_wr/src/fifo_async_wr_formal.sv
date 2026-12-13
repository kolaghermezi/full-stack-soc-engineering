`default_nettype none                                              // Require every net/signal to be explicitly declared; prevents accidental implicit wires.

module fifo_async_wr_formal #(                                   // Begin the write-domain formal harness and its compact proof configuration.

    parameter int unsigned DATA_WIDTH = 8,                       // Keep the payload width small because this proof targets control behavior.

    parameter int unsigned DEPTH = 4                             // Use four entries so wraparound/full behavior remains present with a small state space.

)(                                                               // Begin the formal harness port list.

    input logic                  wr_clk,                          // Unconstrained write-domain clock observed by the formal engine.

    input logic                  wr_rst_n,                        // Unconstrained active-low synchronous write-domain reset.

    input logic                  in_valid,                        // Symbolic producer VALID input.

    input logic [DATA_WIDTH-1:0] in_data,                         // Symbolic producer payload.

    input logic                  rd_clk,                          // Independent unconstrained read-domain clock.

    input logic                  rd_rst_n,                        // Unconstrained active-low synchronous read-domain reset.

    input logic                  out_ready                        // Symbolic consumer READY input.

);                                                              // End the formal harness port list.


    // ========================================================================
    // Derived proof geometry
    // ========================================================================

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;       // Match the DUT pointer width: address bits plus one wrap/history bit.


    // ========================================================================
    // DUT-visible interface signals
    // ========================================================================

    logic                  in_ready;                              // Observe the DUT's producer-facing READY output.

    logic                  full;                                  // Observe the DUT's write-domain FULL flag.

    logic                  out_valid;                             // Observe the DUT's read-domain VALID output.

    logic [DATA_WIDTH-1:0] out_data;                              // Observe the DUT's FWFT/show-ahead read data.

    logic                  empty;                                 // Observe the DUT's read-domain EMPTY flag.


    // ========================================================================
    // FORMAL-only internal-state observation signals
    // ========================================================================
    //
    // These are connected to explicit FORMAL-only outputs on fifo_async.
    // Using real observation ports avoids the unresolved hierarchical
    // references that Yosys previously turned into undriven implicit wires.
    // ========================================================================

    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;                      // Observe the actual registered binary write pointer.

    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;                     // Observe the actual registered Gray-coded write pointer.

    logic                 formal_write_fire;                     // Observe the actual accepted-write event generated inside the DUT.


    // ========================================================================
    // Instantiate the asynchronous FIFO DUT
    // ========================================================================

    fifo_async #(                                                  // Begin FIFO parameter overrides.

        .DATA_WIDTH(DATA_WIDTH),                                  // Use the harness data width.

        .DEPTH(DEPTH)                                             // Use the harness FIFO depth.

    ) dut (                                                       // Instantiate the design under test.

        .wr_clk             (wr_clk),                             // Connect the symbolic write clock.

        .wr_rst_n           (wr_rst_n),                           // Connect the symbolic write-domain reset.

        .in_valid           (in_valid),                           // Connect symbolic producer VALID.

        .in_ready           (in_ready),                           // Observe producer READY.

        .in_data            (in_data),                            // Connect symbolic producer payload.

        .full               (full),                               // Observe write-domain FULL.

        .rd_clk             (rd_clk),                             // Connect the independent symbolic read clock.

        .rd_rst_n           (rd_rst_n),                           // Connect the symbolic read-domain reset.

        .out_valid          (out_valid),                          // Observe read-domain VALID.

        .out_ready          (out_ready),                          // Connect symbolic consumer READY.

        .out_data           (out_data),                           // Observe FWFT output data.

        .empty              (empty),                              // Observe read-domain EMPTY.

        .formal_wr_ptr_bin  (formal_wr_ptr_bin),                  // Observe the DUT's real binary write pointer through its FORMAL-only port.

        .formal_wr_ptr_gray (formal_wr_ptr_gray),                 // Observe the DUT's real Gray-coded write pointer through its FORMAL-only port.

        .formal_write_fire  (formal_write_fire)                   // Observe the DUT's real internal accepted-write event.

    );                                                            // Finish DUT instantiation.


    // ========================================================================
    // Formal clock model
    // ========================================================================
    //
    // wr_clk and rd_clk are unconstrained top-level formal inputs.
    //
    // The .sby file enables "multiclock on", allowing SymbiYosys/Yosys to
    // reason about the two independent domains without imposing one simulation
    // frequency ratio.
    // ========================================================================


    // ========================================================================
    // First-edge reset assumptions
    // ========================================================================
    //
    // The FIFO resets are synchronous.  Therefore each clock domain must
    // actually observe at least one active reset edge before its sequential
    // state can be trusted.
    // ========================================================================

    logic wr_past_valid;                                          // Becomes one after the first observed write-clock edge.

    logic rd_past_valid;                                          // Becomes one after the first observed read-clock edge.


    initial begin                                                  // Establish known bookkeeping state before any formal clock edge.

        wr_past_valid = 1'b0;                                     // No write-clock history exists initially.

        rd_past_valid = 1'b0;                                     // No read-clock history exists initially.

    end                                                            // End bookkeeping initialization.


    always @(posedge wr_clk) begin                                // Execute on every write-clock rising edge.

        if (!wr_past_valid) begin                                 // Detect the first write-clock edge.

            assume (!wr_rst_n);                                   // Require synchronous write reset to be asserted on that first edge.

        end                                                        // End first-write-edge reset assumption.

        wr_past_valid <= 1'b1;                                    // Mark subsequent write-clock history as valid.

    end                                                            // End write-domain bootstrap process.


    always @(posedge rd_clk) begin                                // Execute on every read-clock rising edge.

        if (!rd_past_valid) begin                                 // Detect the first read-clock edge.

            assume (!rd_rst_n);                                   // Require synchronous read reset to be asserted on that first edge.

        end                                                        // End first-read-edge reset assumption.

        rd_past_valid <= 1'b1;                                    // Mark subsequent read-clock history as valid.

    end                                                            // End read-domain bootstrap process.


    // ========================================================================
    // WRITE-DOMAIN SAFETY PROPERTIES
    // ========================================================================

    always @(posedge wr_clk) begin                                // Evaluate write-side safety properties on every rising write-clock edge.

        if (wr_rst_n) begin                                       // Apply normal-operation properties only while write reset is deasserted.

            assert (in_ready == !full);                           // Prove READY is always the logical inverse of FULL.

            assert (formal_write_fire == (in_valid && in_ready)); // Prove the DUT's accepted-write event equals VALID && READY.

            assert (!(full && formal_write_fire));                // Prove a state-changing write can never occur while FULL is asserted.

            assert (                                               // Begin binary-to-Gray encoding invariant.

                formal_wr_ptr_gray ==                              // The registered Gray write pointer must equal...

                (formal_wr_ptr_bin ^ (formal_wr_ptr_bin >> 1))     // ...binary XOR binary shifted right by one.

            );                                                     // End binary-to-Gray invariant.


            // ----------------------------------------------------------------
            // Registered pointer transition behavior
            // ----------------------------------------------------------------
            //
            // Current registered state reflects the sequential update caused by
            // the previous write-clock edge, so $past(formal_write_fire)
            // determines whether the pointer should have advanced.
            // ----------------------------------------------------------------

            if (wr_past_valid && $past(wr_rst_n)) begin           // Compare cycles only when valid non-reset history exists.

                if ($past(formal_write_fire)) begin               // If the previous edge accepted one element...

                    assert (                                       // Begin exact binary-pointer increment assertion.

                        formal_wr_ptr_bin ==                        // Current binary write pointer must equal...

                        $past(formal_wr_ptr_bin) + 1'b1             // ...the previous pointer plus exactly one position.

                    );                                             // End exact pointer-increment assertion.

                end else begin                                     // Otherwise no write was accepted on the previous edge.

                    assert (                                       // Begin binary-pointer stability assertion.

                        formal_wr_ptr_bin == $past(formal_wr_ptr_bin)// Prove the binary pointer did not move.

                    );                                             // End binary-pointer stability assertion.

                    assert (                                       // Begin Gray-pointer stability assertion.

                        formal_wr_ptr_gray == $past(formal_wr_ptr_gray)// Prove the Gray pointer did not move.

                    );                                             // End Gray-pointer stability assertion.

                end                                                 // End previous-write-event branch.

            end                                                     // End valid-history guard.

        end                                                         // End normal-operation guard.

    end                                                             // End primary write-domain safety process.


    // ========================================================================
    // Gray-code one-bit transition property
    // ========================================================================

    always @(posedge wr_clk) begin                                 // Evaluate Gray transition behavior at every write-clock edge.

        if (                                                       // Enter only when a real adjacent write-pointer transition should exist.

            wr_rst_n &&                                            // Current write-domain state must be out of reset.

            wr_past_valid &&                                       // Previous write-clock history must exist.

            $past(wr_rst_n) &&                                     // Previous write-domain state must also be out of reset.

            $past(formal_write_fire)                               // Previous edge must have accepted a write.

        ) begin                                                    // Begin Gray adjacency proof.

            assert (                                               // Begin one-bit Gray transition assertion.

                $onehot(                                           // Exactly one bit must differ between adjacent Gray states.

                    formal_wr_ptr_gray ^                            // XOR the current Gray pointer with...

                    $past(formal_wr_ptr_gray)                       // ...the previous Gray pointer.

                )                                                  // End one-hot expression.

            );                                                     // End Gray adjacency assertion.

        end                                                         // End Gray-transition guard.

    end                                                             // End Gray-transition process.


    // ========================================================================
    // Synchronous write-reset properties
    // ========================================================================
    //
    // Reset is synchronous, so a reset sampled on one wr_clk edge updates the
    // registers after that edge.  The following wr_clk sample must therefore
    // observe the reset values.
    // ========================================================================

    always @(posedge wr_clk) begin                                 // Evaluate registered reset effects at every write-clock edge.

        if (wr_past_valid && $past(!wr_rst_n)) begin               // If the previous write-clock edge sampled reset asserted...

            assert (formal_wr_ptr_bin == '0);                      // ...the binary write pointer must now be zero.

            assert (formal_wr_ptr_gray == '0);                     // ...the Gray write pointer must now be zero.

            assert (full == 1'b0);                                 // ...the registered FULL flag must now be deasserted.

        end                                                         // End synchronous-reset effect check.

    end                                                             // End reset-property process.


endmodule                                                          // End the fifo_async_wr_formal verification harness.

`default_nettype wire                                               // Restore ordinary implicit-net behavior for subsequently compiled files.
