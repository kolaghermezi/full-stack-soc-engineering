
`default_nettype none

// ============================================================================
// Phase 10A-2a: Combinational write-pointer Gray-code verification
// ============================================================================
//
// Purpose:
// Verify that the asynchronous FIFO always computes the correct Gray-coded
// next-state write pointer from its next-state binary write pointer.
//
// This property is independent of:
//   1. Initial pointer values.
//   2. Synchronous reset history.
//   3. Previous clock cycles.
//   4. The existing registered Gray-pointer value.
//
// The next-state relationship is:
//
//     wr_ptr_gray_next = wr_ptr_bin_next ^ (wr_ptr_bin_next >> 1)
//
// Unlike the previous registered-state assertion, this property should not
// require an inductive assumption about the current registered pointers.
// ============================================================================

module fifo_async_wr_gray_formal #(

    parameter int unsigned DATA_WIDTH = 8,     // Width of FIFO data words.

    parameter int unsigned DEPTH = 4           // Number of FIFO entries.

)(

    // Write-clock-domain interface.
    input logic                  wr_clk,
    input logic                  wr_rst_n,
    input logic                  in_valid,
    input logic [DATA_WIDTH-1:0] in_data,

    // Read-clock-domain interface.
    input logic                  rd_clk,
    input logic                  rd_rst_n,
    input logic                  out_ready

);

    // ========================================================================
    // Derived pointer geometry
    // ========================================================================

    // One extra pointer bit distinguishes wraparound from address equality.
    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // ========================================================================
    // Ordinary FIFO outputs
    // ========================================================================

    logic in_ready;                       // Producer READY output.

    logic full;                           // Write-side FULL status.

    logic out_valid;                      // Consumer VALID output.

    logic [DATA_WIDTH-1:0] out_data;      // FIFO head data.

    logic empty;                          // Read-side EMPTY status.

    // ========================================================================
    // Existing FORMAL-only DUT observation signals
    // ========================================================================

    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;
                                           // Registered binary write pointer.

    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;
                                           // Registered Gray-coded write pointer.

    logic formal_write_fire;                // Accepted write transaction.

    // ========================================================================
    // NEW FORMAL-only combinational next-state observations
    // ========================================================================

    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin_next;
                                           // Calculated next binary pointer.

    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray_next;
                                           // Calculated next Gray pointer.

    // ========================================================================
    // DUT instantiation
    // ========================================================================

    fifo_async #(

        .DATA_WIDTH(DATA_WIDTH),           // Use the formal harness data width.

        .DEPTH(DEPTH)                      // Use the formal harness FIFO depth.

    ) dut (

        // Write-domain signals.
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        // Read-domain signals.
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        // Existing formal observations.
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_wr_ptr_gray(formal_wr_ptr_gray),
        .formal_write_fire(formal_write_fire),

        // NEW formal next-state observations.
        .formal_wr_ptr_bin_next(formal_wr_ptr_bin_next),
        .formal_wr_ptr_gray_next(formal_wr_ptr_gray_next)

    );

    // ========================================================================
    // Reference binary-to-Gray conversion function
    // ========================================================================
    //
    // Reflected binary Gray code is calculated using:
    //
    //     G = B XOR (B >> 1)
    //
    // The result has the same bit width as the input binary pointer.
    // ========================================================================

    function automatic logic [PTR_WIDTH-1:0] bin_to_gray(

        input logic [PTR_WIDTH-1:0] binary_value

    );

        bin_to_gray = binary_value ^ (binary_value >> 1);

    endfunction

    // ========================================================================
    // PROPERTY 10A-2a: Next-state Gray-code correctness
    // ========================================================================
    //
    // The FIFO's combinational next-state Gray pointer must be equivalent
    // to the reference Gray encoding of its combinational next binary pointer.
    //
    // This must hold regardless of:
    //
    //   - Whether the write interface accepts a transaction.
    //   - The current binary write-pointer value.
    //   - The current Gray write-pointer value.
    //   - Whether the FIFO is full.
    //   - Read-domain activity.
    //
    // No previous-cycle history is required.
    // ========================================================================

    always @(*) begin

        assert (

            formal_wr_ptr_gray_next ==

            bin_to_gray(formal_wr_ptr_bin_next)

        );

    end

endmodule

`default_nettype wire
