`default_nettype none                                              // Require explicit declarations so misspelled names cannot become implicit wires.

module fifo_async_wr_basic_formal #(                              // Begin the smallest write-side formal proof harness.

    parameter int unsigned DATA_WIDTH = 8,                       // Use an 8-bit payload because data width is irrelevant to these control properties.

    parameter int unsigned DEPTH = 4                             // Use a four-entry FIFO so the instantiated DUT remains representative but compact.

)(                                                               // Begin the harness port list.

    input logic                  wr_clk,                          // Symbolic write-domain clock supplied to the DUT.

    input logic                  wr_rst_n,                        // Symbolic active-low synchronous write-domain reset.

    input logic                  in_valid,                        // Symbolic producer VALID input; the solver may choose either value freely.

    input logic [DATA_WIDTH-1:0] in_data,                         // Symbolic producer payload; unconstrained because this proof does not inspect data.

    input logic                  rd_clk,                          // Symbolic independent read-domain clock supplied to the DUT.

    input logic                  rd_rst_n,                        // Symbolic active-low synchronous read-domain reset.

    input logic                  out_ready                        // Symbolic consumer READY input; permits arbitrary read-side backpressure.

);                                                              // End the formal harness port list.


    // ========================================================================
    // Ordinary DUT outputs observed by this harness
    // ========================================================================

    logic                  in_ready;                              // Observe whether the FIFO can currently accept a producer write.

    logic                  full;                                  // Observe the FIFO's write-domain FULL flag.

    logic                  out_valid;                             // Observe the FIFO's read-domain VALID flag even though this proof does not assert on it.

    logic [DATA_WIDTH-1:0] out_data;                              // Observe the FIFO's FWFT data output so all DUT ports are connected.

    logic                  empty;                                 // Observe the FIFO's read-domain EMPTY flag.


    // ========================================================================
    // FORMAL-only DUT observation signal
    // ========================================================================
    //
    // This proof needs only the internal accepted-write event.
    //
    // fifo_async.sv exposes this signal only when FORMAL is defined, so normal
    // simulation and synthesis interfaces remain unchanged.
    // ========================================================================

    logic formal_write_fire;                                      // Observe the DUT's actual internal write_fire handshake event.


    // ========================================================================
    // Unused FORMAL-only pointer observations
    // ========================================================================
    //
    // fifo_async currently exposes the write pointers whenever FORMAL is
    // defined.  This basic proof does not inspect them, but connecting them
    // keeps the DUT instantiation complete and avoids unused-port ambiguity.
    // ========================================================================

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;       // Reproduce the DUT logical pointer width for the observation nets.

    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;                      // Connected but intentionally not asserted upon in this basic proof.

    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;                     // Connected but intentionally not asserted upon in this basic proof.


    // ========================================================================
    // Instantiate the asynchronous FIFO
    // ========================================================================

    fifo_async #(                                                  // Begin DUT parameter overrides.

        .DATA_WIDTH(DATA_WIDTH),                                  // Match the formal harness data width.

        .DEPTH(DEPTH)                                             // Match the formal harness FIFO depth.

    ) dut (                                                       // Instantiate the FIFO as the design under test.

        .wr_clk             (wr_clk),                             // Connect the symbolic write clock.

        .wr_rst_n           (wr_rst_n),                           // Connect the symbolic write-domain reset.

        .in_valid           (in_valid),                           // Connect symbolic producer VALID.

        .in_ready           (in_ready),                           // Observe producer READY.

        .in_data            (in_data),                            // Connect symbolic producer payload.

        .full               (full),                               // Observe FULL.

        .rd_clk             (rd_clk),                             // Connect the symbolic read clock.

        .rd_rst_n           (rd_rst_n),                           // Connect the symbolic read-domain reset.

        .out_valid          (out_valid),                          // Observe read-side VALID.

        .out_ready          (out_ready),                          // Connect symbolic consumer READY.

        .out_data           (out_data),                           // Observe read-side FWFT data.

        .empty              (empty),                              // Observe EMPTY.

        .formal_wr_ptr_bin  (formal_wr_ptr_bin),                  // Connect the FORMAL-only binary write-pointer observation.

        .formal_wr_ptr_gray (formal_wr_ptr_gray),                 // Connect the FORMAL-only Gray write-pointer observation.

        .formal_write_fire  (formal_write_fire)                   // Connect the FORMAL-only accepted-write observation.

    );                                                            // Finish DUT instantiation.


    // ========================================================================
    // BASIC WRITE-SIDE SAFETY PROPERTIES
    // ========================================================================
    //
    // These are deliberately combinational properties.
    //
    // They do not use $past(), reset history, pointer state, or induction over
    // sequential behavior.  Therefore they are an ideal first "sanity proof"
    // for the write-side ready/valid contract.
    //
    // Because these relationships are intended to hold continuously, the
    // assertions are evaluated in an always @* block rather than only on a
    // clock edge.
    // ========================================================================

    always @* begin                                                // Re-evaluate the basic safety assertions whenever any referenced signal changes.


        // --------------------------------------------------------------------
        // Property 1: READY is the inverse of FULL
        // --------------------------------------------------------------------
        //
        // fifo_async implements:
        //
        //     in_ready = !full
        //
        // Therefore this relationship must hold for every possible state.
        // --------------------------------------------------------------------

        assert (in_ready == !full);                               // Prove that producer READY is asserted exactly when the FIFO is not full.


        // --------------------------------------------------------------------
        // Property 2: internal accepted-write definition
        // --------------------------------------------------------------------
        //
        // A write is accepted only when the producer presents a valid word and
        // the FIFO simultaneously reports READY.
        // --------------------------------------------------------------------

        assert (                                                   // Begin the accepted-write definition assertion.

            formal_write_fire ==                                  // The DUT's internal write event must equal...

            (in_valid && in_ready)                                 // ...the external VALID/READY handshake.

        );                                                         // End the accepted-write definition assertion.


        // --------------------------------------------------------------------
        // Property 3: a write is never accepted while FULL
        // --------------------------------------------------------------------
        //
        // Since FULL forces in_ready low, formal_write_fire must also be low.
        // This is redundant with Properties 1 and 2 by design: redundancy is
        // useful here because it directly proves the externally meaningful
        // safety statement we care about.
        // --------------------------------------------------------------------

        assert (                                                   // Begin the no-write-while-full safety assertion.

            !(full && formal_write_fire)                           // Forbid FULL and an accepted write from being true simultaneously.

        );                                                         // End the no-write-while-full safety assertion.


    end                                                            // End the basic combinational write-safety assertion block.


endmodule                                                          // End the basic write-domain formal harness.

`default_nettype wire                                               // Restore ordinary implicit-net behavior for subsequently compiled files.
