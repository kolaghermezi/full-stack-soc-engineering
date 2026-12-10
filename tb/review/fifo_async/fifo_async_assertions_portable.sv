`timescale 1ns/1ps

`default_nettype none

module fifo_async_assertions #(

    parameter int unsigned DATA_WIDTH = 32,                    // Width in bits of each FIFO data element.

    parameter int unsigned DEPTH = 16,                          // Number of storage locations implemented by the FIFO.

    parameter int unsigned PTR_WIDTH = $clog2(DEPTH) + 1       // Pointer width including wrap-state bit.

)(

    // ========================================================================

    // Write-domain interface

    // ========================================================================

    input logic                  wr_clk,

    input logic                  wr_rst_n,

    input logic                  in_valid,

    input logic                  in_ready,

    input logic [DATA_WIDTH-1:0] in_data,

    input logic                  full,

    input logic                  write_fire,

    // ========================================================================

    // Read-domain interface

    // ========================================================================

    input logic                  rd_clk,

    input logic                  rd_rst_n,

    input logic                  out_valid,

    input logic                  out_ready,

    input logic [DATA_WIDTH-1:0] out_data,

    input logic                  empty,

    input logic                  read_fire,

    // ========================================================================

    // Internal write-pointer state

    // ========================================================================

    input logic [PTR_WIDTH-1:0]  wr_ptr_bin,

    input logic [PTR_WIDTH-1:0]  wr_ptr_gray,

    // ========================================================================

    // Internal read-pointer state

    // ========================================================================

    input logic [PTR_WIDTH-1:0]  rd_ptr_bin,

    input logic [PTR_WIDTH-1:0]  rd_ptr_gray,

    // ========================================================================

    // CDC synchronizer state

    //

    // Write pointer travels into read domain through:

    //

    // wr_ptr_gray -> wr_ptr_gray_sync1 -> wr_ptr_gray_sync2

    //

    // Read pointer travels into write domain through:

    //

    // rd_ptr_gray -> rd_ptr_gray_sync1 -> rd_ptr_gray_sync2

    // ========================================================================

    input logic [PTR_WIDTH-1:0]  wr_ptr_gray_sync1,

    input logic [PTR_WIDTH-1:0]  wr_ptr_gray_sync2,

    input logic [PTR_WIDTH-1:0]  rd_ptr_gray_sync1,

    input logic [PTR_WIDTH-1:0]  rd_ptr_gray_sync2,

    // ========================================================================

    // Assertion statistics

    // ========================================================================

    output longint unsigned wr_assertion_checks,

    output longint unsigned wr_assertion_failures,

    output longint unsigned rd_assertion_checks,

    output longint unsigned rd_assertion_failures,

    output longint unsigned env_assertion_checks,

    output longint unsigned env_assertion_failures

);

    // ========================================================================

    // Previous write-domain state

    // ========================================================================

    logic [PTR_WIDTH-1:0] previous_wr_ptr_bin;

    logic [PTR_WIDTH-1:0] previous_wr_ptr_gray;

    logic [PTR_WIDTH-1:0] previous_rd_ptr_gray_sync1;

    logic                  previous_wr_state_valid;

    // ========================================================================

    // Previous read-domain state

    // ========================================================================

    logic [PTR_WIDTH-1:0] previous_rd_ptr_bin;

    logic [PTR_WIDTH-1:0] previous_rd_ptr_gray;

    logic [PTR_WIDTH-1:0] previous_wr_ptr_gray_sync1;

    logic [DATA_WIDTH-1:0] previous_out_data;

    logic                  previous_out_valid;

    logic                  previous_out_ready;

    logic                  previous_rd_state_valid;

    // ========================================================================

    // Previous producer-interface state

    //

    // These signals verify the ENVIRONMENT'S ready/valid behavior.

    //

    // They are NOT DUT safety assertions.

    //

    // Later, during formal verification, these become assumptions.

    // ========================================================================

    logic [DATA_WIDTH-1:0] previous_in_data;

    logic                  previous_in_valid;

    logic                  previous_in_ready;

    logic                  previous_environment_state_valid;

    // ========================================================================

    // Values sampled immediately at a write-clock edge

    //

    // The DUT updates registers through nonblocking assignments.

    //

    // Therefore:

    //

    //     1. sample transaction/control values at the edge

    //     2. wait #1 for DUT registers to update

    //     3. check post-edge state

    //

    // This file is verification-only and is not intended for synthesis.

    // ========================================================================

    logic                 sampled_write_fire;

    logic                 sampled_full;

    logic                 sampled_wr_reset;

    logic [PTR_WIDTH-1:0] sampled_rd_ptr_gray;

    logic [PTR_WIDTH-1:0] sampled_rd_ptr_gray_sync1;

    // ========================================================================

    // Values sampled immediately at a read-clock edge

    // ========================================================================

    logic                 sampled_read_fire;

    logic                 sampled_empty;

    logic                 sampled_rd_reset;

    logic [PTR_WIDTH-1:0] sampled_wr_ptr_gray;

    logic [PTR_WIDTH-1:0] sampled_wr_ptr_gray_sync1;

    logic [DATA_WIDTH-1:0] sampled_out_data;                   // Capture out_data at the rd_clk edge before DUT NBA updates.
    logic                  sampled_out_valid;                  // Capture out_valid at the rd_clk edge before DUT NBA updates.
    logic                  sampled_out_ready;                  // Capture out_ready at the rd_clk edge before DUT NBA updates.

    // ========================================================================

    // Binary-to-Gray helper

    // ========================================================================

    function automatic logic [PTR_WIDTH-1:0] bin_to_gray(

        input logic [PTR_WIDTH-1:0] binary_value

    );

    begin

        bin_to_gray =

            (binary_value >> 1) ^ binary_value;

    end

    endfunction

    // ========================================================================

    // One-bit-change helper

    //

    // For a legal Gray-code pointer increment:

    //

    //     old_gray XOR new_gray

    //

    // must contain exactly one set bit.

    //

    // This function avoids relying on simulator support for $onehot().

    // ========================================================================

    function automatic logic exactly_one_bit_set(

        input logic [PTR_WIDTH-1:0] value

    );

        logic [PTR_WIDTH-1:0] value_minus_one;

    begin

        value_minus_one = value - {{(PTR_WIDTH-1){1'b0}}, 1'b1};

        exactly_one_bit_set =

            (value != '0) &&

            ((value & value_minus_one) == '0);

    end

    endfunction

    // ========================================================================

    // Write-domain assertion helper

    // ========================================================================

    task automatic wr_check(

        input logic condition,

        input string message

    );

    begin

        wr_assertion_checks = wr_assertion_checks + 1;

        assert (condition === 1'b1)

        else begin

            wr_assertion_failures = wr_assertion_failures + 1;

            $error(

                "FIFO_ASYNC WR ASSERTION FAILED: %s",

                message

            );

        end

    end

    endtask

    // ========================================================================

    // Read-domain assertion helper

    // ========================================================================

    task automatic rd_check(

        input logic condition,

        input string message

    );

    begin

        rd_assertion_checks = rd_assertion_checks + 1;

        assert (condition === 1'b1)

        else begin

            rd_assertion_failures = rd_assertion_failures + 1;

            $error(

                "FIFO_ASYNC RD ASSERTION FAILED: %s",

                message

            );

        end

    end

    endtask

    // ========================================================================

    // Environment assertion helper

    // ========================================================================

    task automatic env_check(

        input logic condition,

        input string message

    );

    begin

        env_assertion_checks = env_assertion_checks + 1;

        assert (condition === 1'b1)

        else begin

            env_assertion_failures = env_assertion_failures + 1;

            $error(

                "FIFO_ASYNC ENVIRONMENT ASSERTION FAILED: %s",

                message

            );

        end

    end

    endtask

    // ========================================================================

    // Initial assertion-monitor state

    // ========================================================================

    initial begin

        wr_assertion_checks = 0;

        wr_assertion_failures = 0;

        rd_assertion_checks = 0;

        rd_assertion_failures = 0;

        env_assertion_checks = 0;

        env_assertion_failures = 0;

        previous_wr_ptr_bin = '0;

        previous_wr_ptr_gray = '0;

        previous_rd_ptr_gray_sync1 = '0;

        previous_wr_state_valid = 1'b0;

        previous_rd_ptr_bin = '0;

        previous_rd_ptr_gray = '0;

        previous_wr_ptr_gray_sync1 = '0;

        previous_out_data = '0;

        previous_out_valid = 1'b0;

        previous_out_ready = 1'b0;

        previous_rd_state_valid = 1'b0;

        previous_in_data = '0;

        previous_in_valid = 1'b0;

        previous_in_ready = 1'b0;

        previous_environment_state_valid = 1'b0;

        sampled_write_fire = 1'b0;

        sampled_full = 1'b0;

        sampled_wr_reset = 1'b0;

        sampled_rd_ptr_gray = '0;

        sampled_rd_ptr_gray_sync1 = '0;

        sampled_read_fire = 1'b0;

        sampled_empty = 1'b1;

        sampled_rd_reset = 1'b0;

        sampled_wr_ptr_gray = '0;

        sampled_wr_ptr_gray_sync1 = '0;

        sampled_out_data = '0;                                // Initialize read-interface data sample.
        sampled_out_valid = 1'b0;                             // Initialize read-interface VALID sample.
        sampled_out_ready = 1'b0;                             // Initialize read-interface READY sample.

    end

    // ========================================================================

    // WRITE-DOMAIN ASSERTIONS

    // ========================================================================

    always @(posedge wr_clk) begin

        // --------------------------------------------------------------------

        // Sample pre-edge values.

        // --------------------------------------------------------------------

        sampled_write_fire = write_fire;

        sampled_full = full;

        sampled_wr_reset = !wr_rst_n;

        sampled_rd_ptr_gray = rd_ptr_gray;

        sampled_rd_ptr_gray_sync1 = rd_ptr_gray_sync1;

        // --------------------------------------------------------------------

        // Wait for DUT nonblocking assignments to update state.

        // --------------------------------------------------------------------

        #1;

        // ====================================================================

        // Reset properties

        // ====================================================================

        if (sampled_wr_reset) begin

            wr_check(

                wr_ptr_bin == '0,

                "write binary pointer must reset to zero"

            );

            wr_check(

                wr_ptr_gray == '0,

                "write Gray pointer must reset to zero"

            );

            wr_check(

                full === 1'b0,

                "FIFO must not report full after write-domain reset"

            );

            wr_check(

                rd_ptr_gray_sync1 == '0,

                "read-pointer synchronizer stage 1 must reset to zero"

            );

            wr_check(

                rd_ptr_gray_sync2 == '0,

                "read-pointer synchronizer stage 2 must reset to zero"

            );

            previous_wr_state_valid = 1'b1;

        end else begin

            // ================================================================

            // Handshake legality

            // ================================================================

            wr_check(

                in_ready === !full,

                "in_ready must equal !full"

            );

            wr_check(

                write_fire === (in_valid && in_ready),

                "write_fire must equal in_valid && in_ready"

            );

            wr_check(

                !(sampled_full && sampled_write_fire),

                "a write must never be accepted while FIFO is full"

            );

            // ================================================================

            // Binary <-> Gray encoding invariant

            // ================================================================

            wr_check(

                wr_ptr_gray == bin_to_gray(wr_ptr_bin),

                "write Gray pointer must equal Gray encoding of binary write pointer"

            );

            // ================================================================

            // Write-pointer state transition

            // ================================================================

            if (previous_wr_state_valid) begin

                if (sampled_write_fire) begin

                    wr_check(

                        wr_ptr_bin ==

                            (previous_wr_ptr_bin +

                             {{(PTR_WIDTH-1){1'b0}}, 1'b1}),

                        "write binary pointer must increment exactly once after accepted write"

                    );

                    wr_check(

                        exactly_one_bit_set(

                            wr_ptr_gray ^ previous_wr_ptr_gray

                        ),

                        "write Gray pointer must change by exactly one bit after accepted write"

                    );

                end else begin

                    wr_check(

                        wr_ptr_bin == previous_wr_ptr_bin,

                        "write binary pointer must remain stable when no write is accepted"

                    );

                    wr_check(

                        wr_ptr_gray == previous_wr_ptr_gray,

                        "write Gray pointer must remain stable when no write is accepted"

                    );

                end

            end

            // ================================================================

            // Read-pointer CDC synchronizer behavior

            //

            // After this wr_clk edge:

            //

            //     stage1 = read Gray pointer sampled at this edge

            //     stage2 = previous stage1 value

            // ================================================================

            wr_check(

                rd_ptr_gray_sync1 == sampled_rd_ptr_gray,

                "read-pointer synchronizer stage 1 must capture read Gray pointer"

            );

            wr_check(

                rd_ptr_gray_sync2 == sampled_rd_ptr_gray_sync1,

                "read-pointer synchronizer stage 2 must capture previous stage-1 value"

            );

            previous_wr_state_valid = 1'b1;

        end

        // --------------------------------------------------------------------

        // Store post-edge state for next wr_clk assertion evaluation.

        // --------------------------------------------------------------------

        previous_wr_ptr_bin = wr_ptr_bin;

        previous_wr_ptr_gray = wr_ptr_gray;

        previous_rd_ptr_gray_sync1 = rd_ptr_gray_sync1;

    end

    // ========================================================================

    // READ-DOMAIN ASSERTIONS

    // ========================================================================

    always @(posedge rd_clk) begin

        // --------------------------------------------------------------------

        // Sample pre-edge transaction state.

        // --------------------------------------------------------------------

        sampled_read_fire = read_fire;

        sampled_empty = empty;

        sampled_rd_reset = !rd_rst_n;

        sampled_wr_ptr_gray = wr_ptr_gray;

        sampled_wr_ptr_gray_sync1 = wr_ptr_gray_sync1;

        sampled_out_data = out_data;                          // Capture the current FWFT head before rd_ptr_bin can advance.
        sampled_out_valid = out_valid;                        // Capture current VALID at the read sampling edge.
        sampled_out_ready = out_ready;                        // Capture current READY at the read sampling edge.


        // --------------------------------------------------------------------

        // Wait for DUT NBA updates.

        // --------------------------------------------------------------------

        #1;

        // ====================================================================

        // Reset properties

        // ====================================================================

        if (sampled_rd_reset) begin

            rd_check(

                rd_ptr_bin == '0,

                "read binary pointer must reset to zero"

            );

            rd_check(

                rd_ptr_gray == '0,

                "read Gray pointer must reset to zero"

            );

            rd_check(

                empty === 1'b1,

                "FIFO must report empty after read-domain reset"

            );

            rd_check(

                wr_ptr_gray_sync1 == '0,

                "write-pointer synchronizer stage 1 must reset to zero"

            );

            rd_check(

                wr_ptr_gray_sync2 == '0,

                "write-pointer synchronizer stage 2 must reset to zero"

            );

            previous_rd_state_valid = 1'b0;                // Reset invalidates previous-cycle temporal comparisons.

        end else begin

            // ================================================================

            // Handshake legality

            // ================================================================

            rd_check(

                out_valid === !empty,

                "out_valid must equal !empty"

            );

            rd_check(

                read_fire === (out_valid && out_ready),

                "read_fire must equal out_valid && out_ready"

            );

            rd_check(

                !(sampled_empty && sampled_read_fire),

                "a read must never be accepted while FIFO is empty"

            );

            // ================================================================

            // Binary <-> Gray encoding invariant

            // ================================================================

            rd_check(

                rd_ptr_gray == bin_to_gray(rd_ptr_bin),

                "read Gray pointer must equal Gray encoding of binary read pointer"

            );

            // ================================================================

            // Read-pointer state transition

            // ================================================================

            if (previous_rd_state_valid) begin

                if (sampled_read_fire) begin

                    rd_check(

                        rd_ptr_bin ==

                            (previous_rd_ptr_bin +

                             {{(PTR_WIDTH-1){1'b0}}, 1'b1}),

                        "read binary pointer must increment exactly once after accepted read"

                    );

                    rd_check(

                        exactly_one_bit_set(

                            rd_ptr_gray ^ previous_rd_ptr_gray

                        ),

                        "read Gray pointer must change by exactly one bit after accepted read"

                    );

                end else begin

                    rd_check(

                        rd_ptr_bin == previous_rd_ptr_bin,

                        "read binary pointer must remain stable when no read is accepted"

                    );

                    rd_check(

                        rd_ptr_gray == previous_rd_ptr_gray,

                        "read Gray pointer must remain stable when no read is accepted"

                    );

                end

            end

            // ================================================================

            // Write-pointer CDC synchronizer behavior

            // ================================================================

            rd_check(

                wr_ptr_gray_sync1 == sampled_wr_ptr_gray,

                "write-pointer synchronizer stage 1 must capture write Gray pointer"

            );

            rd_check(

                wr_ptr_gray_sync2 == sampled_wr_ptr_gray_sync1,

                "write-pointer synchronizer stage 2 must capture previous stage-1 value"

            );

            // ================================================================

            // FWFT/backpressure stability

            //

            // If a valid output was stalled during the previous read cycle,

            // the FIFO head must remain unchanged because no read occurred.

            // ================================================================

            if (

                previous_rd_state_valid &&

                previous_out_valid &&

                !previous_out_ready

            ) begin

                rd_check(

                    sampled_out_data === previous_out_data,

                    "FWFT output data must remain stable while valid data is backpressured"

                );

            end

            previous_rd_state_valid = 1'b1;

        end

        // --------------------------------------------------------------------

        // Save current read-side state.

        // --------------------------------------------------------------------

        previous_rd_ptr_bin = rd_ptr_bin;

        previous_rd_ptr_gray = rd_ptr_gray;

        previous_wr_ptr_gray_sync1 = wr_ptr_gray_sync1;

        previous_out_data = sampled_out_data;                 // Save this edge's pre-NBA FIFO head for the next stability check.

        previous_out_valid = sampled_out_valid;               // Save this edge's pre-NBA VALID state.

        previous_out_ready = sampled_out_ready;               // Save this edge's pre-NBA READY state.

    end

    // ========================================================================

    // ENVIRONMENT / READY-VALID ASSERTIONS

    //

    // This checks the PRODUCER, not the FIFO.

    //

    // If VALID is asserted while READY is low, the producer is obligated to

    // retain both VALID and DATA until the transfer is accepted.

    //

    // In Phase 10 formal verification this becomes an ASSUMPTION on the

    // environment rather than an assertion about the DUT.

    // ========================================================================

    
    always @(posedge wr_clk) begin
        if (
            wr_rst_n &&
            previous_environment_state_valid &&
            previous_in_valid &&
            !previous_in_ready
        ) begin
            env_check(
                in_valid === 1'b1,
                "producer must retain valid after a stalled rising edge"
            );
            env_check(
                in_data === previous_in_data,
                "producer must retain payload after a stalled rising edge"
            );
        end
        previous_in_valid = in_valid;
        previous_in_ready = in_ready;
        previous_in_data = in_data;
        previous_environment_state_valid = wr_rst_n;
    end

endmodule

`default_nettype wire
