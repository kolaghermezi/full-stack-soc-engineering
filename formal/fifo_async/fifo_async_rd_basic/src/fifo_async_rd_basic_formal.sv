
`default_nettype none

// ============================================================================
// Phase 10B-1: Asynchronous FIFO Read-Domain Handshake Safety
//
// Purpose:
//   1. Verify the output-valid / empty relationship.
//   2. Verify that an accepted read requires valid data and ready consumer.
//   3. Verify that reads cannot be accepted while the FIFO is empty.
//
// Configuration:
//   DATA_WIDTH = 8
//   DEPTH      = 4
//
// Clock model:
//   Both wr_clk and rd_clk are independent formal inputs.
//
// No initial reset or clock-ratio assumptions are imposed.
// ============================================================================

module fifo_async_rd_basic_formal #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH      = 4
)(
    input logic wr_clk,
    input logic rd_clk,

    input logic wr_rst_n,
    input logic rd_rst_n,

    input logic in_valid,
    input logic out_ready,

    input logic [DATA_WIDTH-1:0] in_data
);

    // ========================================================================
    // DUT interface signals
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // DUT instantiation
    // ========================================================================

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
        .empty(empty)
    );

    // ========================================================================
    // Formal properties
    // ========================================================================

    // Read interface handshake:
    // A read is accepted only when the producer supplies valid data
    // and the consumer asserts ready.

    wire accepted_read;

    assign accepted_read = out_valid && out_ready;

    always_comb begin

        // Property 1:
        // The FIFO must advertise valid output precisely when not empty.
        assert(out_valid == !empty);

        // Property 2:
        // An empty FIFO must not advertise valid output data.
        if (empty) begin
            assert(!out_valid);
        end

        // Property 3:
        // An empty FIFO must never complete an output handshake.
        assert(!(empty && accepted_read));

        // Property 4:
        // Whenever a read handshake occurs, output data must be valid.
        if (accepted_read) begin
            assert(out_valid);
            assert(out_ready);
        end

    end

endmodule

`default_nettype wire
