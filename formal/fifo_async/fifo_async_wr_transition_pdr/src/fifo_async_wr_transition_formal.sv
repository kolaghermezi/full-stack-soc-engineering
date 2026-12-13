
`default_nettype none

// ============================================================================
// Phase 10A-2b: Registered write-pointer transition verification
// ============================================================================
//
// Purpose:
// Verify that the asynchronous FIFO correctly registers its calculated
// binary and Gray-coded write pointers at each rising edge of wr_clk.
//
// The verification checks two operating conditions:
//
// 1. Synchronous write-domain reset:
//
//        wr_ptr_bin  = 0
//        wr_ptr_gray = 0
//
// 2. Normal write-domain operation:
//
//        wr_ptr_bin  = previously sampled wr_ptr_bin_next
//        wr_ptr_gray = previously sampled wr_ptr_gray_next
//
// Rather than using $past(), this harness explicitly records the expected
// pointer values in auxiliary registers.
//
// These auxiliary registers are verification-only constructs.
// They do not modify the FIFO's functional behavior.
//
// ============================================================================

module fifo_async_wr_transition_formal #(

    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH = 4        

)(

    input logic                  wr_clk,
    input logic                  wr_rst_n,
    input logic                  in_valid,
    input logic [DATA_WIDTH-1:0] in_data,

    // The read reset and consumer remain symbolic.
    // This isolated proof uses wr_clk for both DUT clock ports.
    input logic                  rd_rst_n,
    input logic                  out_ready

);

    // ========================================================================
    // Derived pointer geometry
    // ========================================================================

    // Pointer width includes one additional wraparound bit.
    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // ========================================================================
    // Ordinary DUT outputs
    // ========================================================================

    logic in_ready;                       // Producer READY output.
    logic full;                           // Write-domain FULL indication.
    logic out_valid;                      // Consumer VALID output.
    logic [DATA_WIDTH-1:0] out_data;      // FIFO output data.
    logic empty;                          // Read-domain EMPTY indication.

    // ========================================================================
    // FORMAL-only observation signals
    // ========================================================================

    // Actual registered binary write pointer.
    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;

    // Actual registered Gray-coded write pointer.
    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;

    // Accepted write-event signal.
    logic formal_write_fire;

    // Actual calculated next binary write pointer.
    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin_next;

    // Actual calculated next Gray-coded write pointer.
    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray_next;

    // ========================================================================
    // Device under test
    // ========================================================================

    fifo_async #(

        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)

    ) dut (

        // Write-domain connections.
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        // Read-domain connections.
        .rd_clk(wr_clk),   // replaced .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        // Registered state observations.
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_wr_ptr_gray(formal_wr_ptr_gray),

        // Write transaction observation.
        .formal_write_fire(formal_write_fire),

        // Combinational next-state observations.
        .formal_wr_ptr_bin_next(formal_wr_ptr_bin_next),
        .formal_wr_ptr_gray_next(formal_wr_ptr_gray_next)

    );

    // ========================================================================
    // Verification-only expected pointer registers
    // ========================================================================

    // Expected registered binary pointer after the previous write edge.
    logic [PTR_WIDTH-1:0] expected_bin;

    // Expected registered Gray pointer after the previous write edge.
    logic [PTR_WIDTH-1:0] expected_gray;

    // Indicates that an earlier write-clock edge has supplied expectations.
    logic expected_valid;

    // ========================================================================
    // Initial state of the verification bookkeeping
    // ========================================================================
    //
    // At formal time zero, no write-clock edge has yet been observed.
    //
    // The DUT pointer registers are not assigned artificial initial values.
    //
    // Assertions begin only after expected pointer values have been
    // captured from an earlier write-clock edge.
    // ========================================================================

    initial begin

        expected_valid = 1'b0;

    end

    // ========================================================================
    // PROPERTY 10A-2b: Registered write-pointer transitions
    // ========================================================================
    //
    // At each rising write-clock edge:
    //
    // 1. Compare the current DUT registers against the expected values
    //    captured at the preceding write-clock edge.
    //
    // 2. Determine the values the DUT should register at this edge.
    //
    // 3. Store those values in verification-only expectation registers.
    //
    // Nonblocking assignments ensure that expectations update after
    // the values used by the assertions have been sampled.
    //
    // A write-domain synchronous reset overrides the calculated next-state
    // pointers and forces both registered pointers to zero.
    // ========================================================================

    always @(posedge wr_clk) begin

        // --------------------------------------------------------------------
        // Part A: Verify the previous write-clock transition
        // --------------------------------------------------------------------

        if (expected_valid) begin

            // Binary register must match the expected previous result.
            assert (
                formal_wr_ptr_bin == expected_bin
            );

            // Gray register must match the expected previous result.
            assert (
                formal_wr_ptr_gray == expected_gray
            );

        end

        // --------------------------------------------------------------------
        // Part B: Capture expectations for the current write-clock edge
        // --------------------------------------------------------------------

        if (!wr_rst_n) begin

            // Synchronous reset forces both pointer registers to zero.
            expected_bin <= '0;

            expected_gray <= '0;

        end else begin

            // Normal operation loads the calculated next binary pointer.
            expected_bin <= formal_wr_ptr_bin_next;

            // Normal operation loads the calculated next Gray pointer.
            expected_gray <= formal_wr_ptr_gray_next;

        end

        // --------------------------------------------------------------------
        // Part C: Enable checking after the first write-clock edge
        // --------------------------------------------------------------------

        expected_valid <= 1'b1;

    end

endmodule

`default_nettype wire
