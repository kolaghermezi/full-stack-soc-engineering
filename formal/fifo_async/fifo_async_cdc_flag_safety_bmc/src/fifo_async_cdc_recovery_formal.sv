`timescale 1ns/1ps
`default_nettype none

// ============================================================================
// Phase 10C-6C: CDC Full/Empty Recovery Coverage
//
// FIFO configuration: DATA_WIDTH=8, DEPTH=4
//
// Define FIFO_CDC_FULL for full-flag recovery.
// Leave it undefined for empty-flag recovery.
//
// Independent wr_clk and rd_clk.
// No reference memory or symbolic transaction scoreboard.
// ============================================================================

module fifo_async_cdc_recovery_formal #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH = 4
)(
    input logic wr_clk,
    input logic rd_clk,
    input logic wr_rst_n,
    input logic rd_rst_n,
    input logic in_valid,
    input logic out_ready,
    input logic [DATA_WIDTH-1:0] in_data
);

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    wire in_ready;
    wire full;
    wire out_valid;
    wire empty;
    wire [DATA_WIDTH-1:0] out_data;

    wire formal_write_fire;
    wire formal_read_fire;


    // ============================================================
    // FORMAL CDC OBSERVATION SIGNALS
    // ============================================================

    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_next;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_next;

    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_sync1;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_sync2;

    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_sync1;
    wire [PTR_WIDTH-1:0] formal_wr_ptr_gray_sync2;

    // ------------------------------------------------------------------------
    // DUT
    // ------------------------------------------------------------------------

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty),

        
        .formal_write_fire(formal_write_fire),
        .formal_read_fire(formal_read_fire),

        .formal_wr_ptr_gray_next(formal_wr_ptr_gray_next),
        .formal_rd_ptr_gray_next(formal_rd_ptr_gray_next),

        .formal_rd_ptr_gray_sync1(formal_rd_ptr_gray_sync1),
        .formal_rd_ptr_gray_sync2(formal_rd_ptr_gray_sync2),

        .formal_wr_ptr_gray_sync1(formal_wr_ptr_gray_sync1),
        .formal_wr_ptr_gray_sync2(formal_wr_ptr_gray_sync2)
    );

    // ------------------------------------------------------------------------
    // Initialization protocol
    // ------------------------------------------------------------------------

    logic wr_reset_seen;
    logic rd_reset_seen;

    initial begin
        wr_reset_seen = 1'b0;
        rd_reset_seen = 1'b0;
    end

    always @(posedge wr_clk) begin
        if (!wr_rst_n)
            wr_reset_seen <= 1'b1;
    end

    always @(posedge rd_clk) begin
        if (!rd_rst_n)
            rd_reset_seen <= 1'b1;
    end

    wire initialization_complete =
        wr_reset_seen && rd_reset_seen;

    always_comb begin
        if (!initialization_complete) begin
            assume(!wr_rst_n);
            assume(!rd_rst_n);
            assume(!in_valid);
            assume(!out_ready);
        end else begin
            assume(wr_rst_n);
            assume(rd_rst_n);
        end
    end

    // ------------------------------------------------------------------------
    // Reference observations, not additional functional hardware
    // ------------------------------------------------------------------------

    logic saw_full;
    logic saw_empty;

    logic saw_read_while_full;
    logic saw_write_while_empty;

    // Pointer values expected to propagate across the CDC.
    // These capture the source-domain pointer NEXT value
    // at the accepted operation that triggers recovery.

    logic [PTR_WIDTH-1:0] released_read_gray;
    logic [PTR_WIDTH-1:0] released_write_gray;

    // Count destination clock edges after the trigger.

    logic [3:0] wr_edges_after_read;
    logic [3:0] rd_edges_after_write;

    initial begin
        saw_full = 1'b0;
        saw_empty = 1'b0;

        saw_read_while_full = 1'b0;
        saw_write_while_empty = 1'b0;

        wr_edges_after_read = 4'd0;
        rd_edges_after_write = 4'd0;
    end

    // ------------------------------------------------------------------------
    // Write-domain monitoring
    // ------------------------------------------------------------------------

    always @(posedge wr_clk) begin
        if (initialization_complete) begin

            if (full)
                saw_full <= 1'b1;

            // Capture the first accepted write occurring while
            // the read domain still reports empty.
            if (!saw_write_while_empty &&
                empty &&
                formal_write_fire) begin

                saw_write_while_empty <= 1'b1;
                released_write_gray <= formal_wr_ptr_gray_next;

            end

            if (saw_read_while_full &&
                wr_edges_after_read != 4'd15) begin

                wr_edges_after_read <= wr_edges_after_read + 1'b1;

            end

        end
    end

    // ------------------------------------------------------------------------
    // Read-domain monitoring
    // ------------------------------------------------------------------------

    always @(posedge rd_clk) begin
        if (initialization_complete) begin

            if (empty)
                saw_empty <= 1'b1;

            // Capture the first accepted read while the write
            // domain still reports full.
            if (!saw_read_while_full &&
                full &&
                formal_read_fire) begin

                saw_read_while_full <= 1'b1;
                released_read_gray <= formal_rd_ptr_gray_next;

            end

            if (saw_write_while_empty &&
                rd_edges_after_write != 4'd15) begin

                rd_edges_after_write <= rd_edges_after_write + 1'b1;

            end

        end
    end

    // ------------------------------------------------------------------------
    // Diagnostic synchronization conditions
    // ------------------------------------------------------------------------

    // Read pointer crossing into the write domain.
    wire read_pointer_propagated =
        (formal_rd_ptr_gray_sync1 == released_read_gray) &&
        (formal_rd_ptr_gray_sync2 == released_read_gray);

    // Write pointer crossing into the read domain.
    wire write_pointer_propagated =
        (formal_wr_ptr_gray_sync1 == released_write_gray) &&
        (formal_wr_ptr_gray_sync2 == released_write_gray);

    // ------------------------------------------------------------------------
    // Coverage targets
    // ------------------------------------------------------------------------

`ifdef FIFO_CDC_FULL

    // FULL RECOVERY
    //
    // A full FIFO has been observed.
    // At least one read is accepted while full is asserted.
    // Both write-domain read-pointer synchronizer stages
    // observe the captured updated read pointer.
    // At least three write-clock edges are observed after
    // the accepted read.
    // The registered full flag is now deasserted.

    always @(posedge wr_clk) begin
        cover(
            initialization_complete &&
            saw_full &&
            saw_read_while_full &&
            (wr_edges_after_read >= 4'd3) &&
            read_pointer_propagated &&
            !full
        );
    end

`else

    // EMPTY RECOVERY
    //
    // An empty FIFO has been observed.
    // At least one write is accepted while empty is asserted.
    // Both read-domain write-pointer synchronizer stages
    // observe the captured updated write pointer.
    // At least three read-clock edges are observed after
    // the accepted write.
    // The registered empty flag is now deasserted.

    always @(posedge rd_clk) begin
        cover(
            initialization_complete &&
            saw_empty &&
            saw_write_while_empty &&
            (rd_edges_after_write >= 4'd3) &&
            write_pointer_propagated &&
            !empty
        );
    end

`endif


    // ============================================================
    // PHASE 10C-6D
    // Registered FULL / EMPTY Flag Safety Assertions
    //
    // Enabled only when FIFO_CDC_ASSERT is defined.
    //
    // Each expected flag is captured using PRE-EDGE values.
    // At the next local clock edge, the registered DUT flag
    // must equal that previously captured expectation.
    // ============================================================

`ifdef FIFO_CDC_ASSERT

    // ------------------------------------------------------------
    // Full-flag comparison
    // ------------------------------------------------------------

    wire [PTR_WIDTH-1:0] inverted_rd_gray =
        {
            ~formal_rd_ptr_gray_sync2[PTR_WIDTH-1:
                                     PTR_WIDTH-2],
             formal_rd_ptr_gray_sync2[PTR_WIDTH-3:0]
        };

    wire expected_full_next =
        (formal_wr_ptr_gray_next == inverted_rd_gray);

    logic expected_full_q;
    logic full_check_valid;

    initial begin
        expected_full_q = 1'b0;
        full_check_valid = 1'b0;
    end

    always @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            expected_full_q <= 1'b0;
            full_check_valid <= 1'b0;

        end else begin

            // Compare against the expected result captured
            // at the preceding write-clock edge.
            if (full_check_valid) begin
                assert(full == expected_full_q);
            end

            // Capture the comparison used for the current
            // write-clock edge's registered flag update.
            expected_full_q <= expected_full_next;

            full_check_valid <= 1'b1;

        end
    end

    // ------------------------------------------------------------
    // Empty-flag comparison
    // ------------------------------------------------------------

    wire expected_empty_next =
        (formal_rd_ptr_gray_next ==
         formal_wr_ptr_gray_sync2);

    logic expected_empty_q;
    logic empty_check_valid;

    initial begin
        expected_empty_q = 1'b0;
        empty_check_valid = 1'b0;
    end

    always @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            expected_empty_q <= 1'b0;
            empty_check_valid <= 1'b0;

        end else begin

            // Compare against the expected result captured
            // at the preceding read-clock edge.
            if (empty_check_valid) begin
                assert(empty == expected_empty_q);
            end

            // Capture the comparison used for the current
            // read-clock edge's registered flag update.
            expected_empty_q <= expected_empty_next;

            empty_check_valid <= 1'b1;

        end
    end

`endif

endmodule

`default_nettype wire
