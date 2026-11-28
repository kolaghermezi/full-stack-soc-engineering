
`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// PHASE 10C-2
// Independent-Clock Gray-Pointer Transition Verification
//
// Verification objectives:
//
// P1. The registered write Gray pointer encodes the binary write pointer.
//
// P2. The registered read Gray pointer encodes the binary read pointer.
//
// P3. An accepted write produces exactly one changed Gray-code bit in
//     the predicted write pointer.
//
// P4. An accepted read produces exactly one changed Gray-code bit in
//     the predicted read pointer.
//
// P5. Without an accepted handshake, the corresponding pointer holds.
//
// P6. Synchronous reset clears the corresponding registered pointers.
//
// P7. The predicted Gray pointer equals the Gray encoding of the
//     predicted binary pointer.
//
// Clock configuration:
//
//     wr_clk and rd_clk are independent formal input clocks.
//
// Reset configuration:
//
//     Each domain is checked after its own synchronous reset has been
//     sampled at least once.
//
// IMPORTANT:
//
//     This harness verifies RTL logical properties.
//
//     It does not model analog metastability, Gray-bus physical skew,
//     synchronizer MTBF, or physical timing signoff.
// ============================================================================

module fifo_async_cdc_gray_formal #(

    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH      = 4

)(

    // ========================================================================
    // Independent clock inputs
    // ========================================================================

    input logic wr_clk,
    input logic rd_clk,

    // ========================================================================
    // Independent synchronous active-low resets
    // ========================================================================

    input logic wr_rst_n,
    input logic rd_rst_n,

    // ========================================================================
    // FIFO stimulus inputs
    // ========================================================================

    input logic in_valid,
    input logic out_ready,

    input logic [DATA_WIDTH-1:0] in_data

);

    // ========================================================================
    // Pointer geometry
    // ========================================================================

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // ========================================================================
    // Public FIFO interface signals
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // Internal formal observation signals
    // ========================================================================

    // Registered binary write pointer.
    wire [PTR_WIDTH-1:0] formal_wr_ptr_bin;

    // Registered Gray-coded write pointer.
    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray;

    // Predicted next binary write pointer.
    wire [PTR_WIDTH-1:0] formal_wr_ptr_bin_next;

    // Predicted next Gray-coded write pointer.
    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_next;

    // Registered binary read pointer.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;

    // Registered Gray-coded read pointer.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray;

    // Predicted next binary read pointer.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin_next;

    // Predicted next Gray-coded read pointer.
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_next;

    // Actual accepted-write handshake.
    wire formal_write_fire;

    // Actual accepted-read handshake.
    wire formal_read_fire;

    // ========================================================================
    // DEVICE UNDER TEST
    // ========================================================================

    // Instantiate the actual asynchronous FIFO implementation.
    //
    // The clock inputs remain separate.
    //
    // The FORMAL observation ports expose actual internal DUT signals.
    //
    // No separate pointer implementation is substituted for the DUT.

    fifo_async #(

        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)

    ) dut (

        // --------------------------------------------------------------------
        // Write-domain interface
        // --------------------------------------------------------------------

        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),

        .full(full),

        // --------------------------------------------------------------------
        // Read-domain interface
        // --------------------------------------------------------------------

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),

        .empty(empty),

        // --------------------------------------------------------------------
        // Write-domain formal observations
        // --------------------------------------------------------------------

        .formal_wr_ptr_bin(formal_wr_ptr_bin),

        .formal_wr_ptr_gray(formal_wr_ptr_gray),

        .formal_wr_ptr_bin_next(formal_wr_ptr_bin_next),

        .formal_wr_ptr_gray_next(formal_wr_ptr_gray_next),

        .formal_write_fire(formal_write_fire),

        // --------------------------------------------------------------------
        // Read-domain formal observations
        // --------------------------------------------------------------------

        .formal_rd_ptr_bin(formal_rd_ptr_bin),

        .formal_rd_ptr_gray(formal_rd_ptr_gray),

        .formal_rd_ptr_bin_next(formal_rd_ptr_bin_next),

        .formal_rd_ptr_gray_next(formal_rd_ptr_gray_next),

        .formal_read_fire(formal_read_fire)

    );

    // ========================================================================
    // GRAY-POINTER TRANSITION DIFFERENCES
    // ========================================================================

    // These signals compare the CURRENT registered Gray pointer
    // against the COMBINATIONAL predicted next Gray pointer.
    //
    // They do not depend on $past().
    //
    // Consequently, there is no ambiguity about previous clock samples
    // when evaluating the next-state combinational relationship.

    wire [PTR_WIDTH-1:0] wr_next_delta;

    wire [PTR_WIDTH-1:0] rd_next_delta;

    assign wr_next_delta =
        formal_wr_ptr_gray_next ^ formal_wr_ptr_gray;

    assign rd_next_delta =
        formal_rd_ptr_gray_next ^ formal_rd_ptr_gray;

    // ========================================================================
    // RESET-HISTORY TRACKING
    // ========================================================================

    // The registered binary and Gray pointers are not initialized by
    // initial-value assignments in the functional FIFO.
    //
    // They become known after their synchronous reset is sampled.
    //
    // We therefore track whether each clock domain has sampled reset.
    //
    // No assumption is made that the two clock domains leave reset at
    // the same time.

    logic wr_reset_seen;
    logic rd_reset_seen;

    initial begin

        wr_reset_seen = 1'b0;

        rd_reset_seen = 1'b0;

    end

    // Track whether a write-clock edge has sampled asserted reset.
    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            wr_reset_seen <= 1'b1;

        end

    end

    // Track whether a read-clock edge has sampled asserted reset.
    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            rd_reset_seen <= 1'b1;

        end

    end

    // ========================================================================
    // WRITE-DOMAIN REGISTERED GRAY ENCODING
    // ========================================================================

    // P1:
    //
    // Once the write domain has sampled reset, its registered Gray
    // pointer must equal the Gray encoding of its registered binary
    // pointer.
    //
    // This is checked at every write-clock edge after initialization.

    always @(posedge wr_clk) begin

        if (wr_reset_seen) begin

            assert(

                formal_wr_ptr_gray ==

                (
                    formal_wr_ptr_bin ^
                    (formal_wr_ptr_bin >> 1)
                )

            );

        end

    end

    // ========================================================================
    // READ-DOMAIN REGISTERED GRAY ENCODING
    // ========================================================================

    // P2:
    //
    // Once the read domain has sampled reset, its registered Gray
    // pointer must equal the Gray encoding of its registered binary
    // pointer.

    always @(posedge rd_clk) begin

        if (rd_reset_seen) begin

            assert(

                formal_rd_ptr_gray ==

                (
                    formal_rd_ptr_bin ^
                    (formal_rd_ptr_bin >> 1)
                )

            );

        end

    end

    // ========================================================================
    // WRITE-DOMAIN COMBINATIONAL NEXT-STATE VERIFICATION
    // ========================================================================

    // Verify the predicted write-pointer relationships only after
    // the write domain has sampled reset and reset is inactive.
    //
    // During a synchronous reset, the registered pointer will be
    // assigned zero rather than the normal combinational next state.

    always_comb begin

        if (wr_reset_seen && wr_rst_n) begin

            // ================================================================
            // P7: Predicted binary-to-Gray correspondence
            // ================================================================

            assert(

                formal_wr_ptr_gray_next ==

                (
                    formal_wr_ptr_bin_next ^
                    (formal_wr_ptr_bin_next >> 1)
                )

            );

            // ================================================================
            // P3: Accepted-write Gray transition
            // ================================================================

            if (formal_write_fire) begin

                // An accepted write advances the binary pointer.
                assert(

                    formal_wr_ptr_bin_next ==
                    (formal_wr_ptr_bin + 1'b1)

                );

                // A valid Gray-code increment changes exactly one bit.
                assert(wr_next_delta != '0);

                assert(

                    (
                        wr_next_delta &
                        (wr_next_delta - 1'b1)
                    ) == '0

                );

            end else begin

                // ============================================================
                // P5: Write-pointer hold
                // ============================================================

                assert(

                    formal_wr_ptr_bin_next ==
                    formal_wr_ptr_bin

                );

                assert(wr_next_delta == '0);

            end

        end

    end

    // ========================================================================
    // READ-DOMAIN COMBINATIONAL NEXT-STATE VERIFICATION
    // ========================================================================

    // Verify the predicted read-pointer relationships only after
    // the read domain has sampled reset and reset is inactive.

    always_comb begin

        if (rd_reset_seen && rd_rst_n) begin

            // ================================================================
            // P7: Predicted binary-to-Gray correspondence
            // ================================================================

            assert(

                formal_rd_ptr_gray_next ==

                (
                    formal_rd_ptr_bin_next ^
                    (formal_rd_ptr_bin_next >> 1)
                )

            );

            // ================================================================
            // P4: Accepted-read Gray transition
            // ================================================================

            if (formal_read_fire) begin

                // An accepted read advances the binary pointer.
                assert(

                    formal_rd_ptr_bin_next ==
                    (formal_rd_ptr_bin + 1'b1)

                );

                // A valid Gray-code increment changes exactly one bit.
                assert(rd_next_delta != '0);

                assert(

                    (
                        rd_next_delta &
                        (rd_next_delta - 1'b1)
                    ) == '0

                );

            end else begin

                // ============================================================
                // P5: Read-pointer hold
                // ============================================================

                assert(

                    formal_rd_ptr_bin_next ==
                    formal_rd_ptr_bin

                );

                assert(rd_next_delta == '0);

            end

        end

    end

    // ========================================================================
    // SYNCHRONOUS RESET VERIFICATION
    // ========================================================================

    // We use explicit expected-value monitors for the reset outputs.
    //
    // Each monitor captures whether reset was asserted at a domain
    // clock edge, and compares the actual registered pointers on the
    // following edge.
    //
    // This avoids mixing normal Gray transitions with reset transitions.

    logic wr_prev_reset;
    logic rd_prev_reset;

    logic wr_prev_valid;
    logic rd_prev_valid;

    initial begin

        wr_prev_valid = 1'b0;
        rd_prev_valid = 1'b0;

    end

    // ------------------------------------------------------------------------
    // Write-domain reset behavior
    // ------------------------------------------------------------------------

    always @(posedge wr_clk) begin

        if (wr_prev_valid && wr_prev_reset) begin

            // P6: Synchronous write reset clears both pointer registers.
            assert(formal_wr_ptr_bin == '0);

            assert(formal_wr_ptr_gray == '0);

        end

        wr_prev_reset <= !wr_rst_n;

        wr_prev_valid <= 1'b1;

    end

    // ------------------------------------------------------------------------
    // Read-domain reset behavior
    // ------------------------------------------------------------------------

    always @(posedge rd_clk) begin

        if (rd_prev_valid && rd_prev_reset) begin

            // P6: Synchronous read reset clears both pointer registers.
            assert(formal_rd_ptr_bin == '0);

            assert(formal_rd_ptr_gray == '0);

        end

        rd_prev_reset <= !rd_rst_n;

        rd_prev_valid <= 1'b1;

    end

endmodule

`default_nettype wire