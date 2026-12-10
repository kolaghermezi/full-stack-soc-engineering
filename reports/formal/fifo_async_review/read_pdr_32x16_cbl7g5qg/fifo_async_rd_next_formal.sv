
`timescale 1ns/1ps

`default_nettype none

// ============================================================================
// Phase 10B-2a
//
// Asynchronous FIFO: Read-Pointer Combinational Next-State Verification
//
// Properties:
//   P1. Internal read_fire equals the output ready/valid handshake.
//   P2. Accepted reads increment the binary read pointer.
//   P3. Unaccepted reads preserve the binary read pointer.
//   P4. Gray next-state equals the Gray encoding of binary next-state.
//
// Parameters:
//   DATA_WIDTH = 8
//   DEPTH      = 4
//
// Clock model:
//   Independent, unconstrained write and read clocks.
//
// No assumptions on initial pointer state are required because these
// properties describe combinational relationships.
// ============================================================================

module fifo_async_rd_next_formal #(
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
    // Pointer geometry
    // ========================================================================

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);

    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1;

    // ========================================================================
    // Public DUT outputs
    // ========================================================================

    wire in_ready;
    wire full;

    wire out_valid;
    wire empty;

    wire [DATA_WIDTH-1:0] out_data;

    // ========================================================================
    // FORMAL-only read-domain observation outputs
    // ========================================================================

    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray;

    wire formal_read_fire;

    wire [PTR_WIDTH-1:0] formal_rd_ptr_bin_next;
    wire [PTR_WIDTH-1:0] formal_rd_ptr_gray_next;

    // ========================================================================
    // DUT instantiation
    // ========================================================================

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (

        // Write-domain interface
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),

        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),

        .full(full),

        // Read-domain interface
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),

        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),

        .empty(empty),

        // Read-domain observation ports
        .formal_rd_ptr_bin(formal_rd_ptr_bin),
        .formal_rd_ptr_gray(formal_rd_ptr_gray),

        .formal_read_fire(formal_read_fire),

        .formal_rd_ptr_bin_next(formal_rd_ptr_bin_next),
        .formal_rd_ptr_gray_next(formal_rd_ptr_gray_next)
    );

    // ========================================================================
    // Independent expected-value calculations
    // ========================================================================

    wire expected_read_fire;

    assign expected_read_fire = out_valid && out_ready;

    wire [PTR_WIDTH-1:0] expected_bin_next;

    assign expected_bin_next =
        formal_rd_ptr_bin +
        {{(PTR_WIDTH-1){1'b0}}, expected_read_fire};

    wire [PTR_WIDTH-1:0] expected_gray_next;

    assign expected_gray_next =
        expected_bin_next ^ (expected_bin_next >> 1);

    // ========================================================================
    // Formal assertions
    // ========================================================================

    always_comb begin

        // P1: The internal read event must equal the interface handshake.
        assert(formal_read_fire == expected_read_fire);

        // P2/P3: One accepted read increments the binary pointer;
        // otherwise, the pointer must remain unchanged.
        assert(formal_rd_ptr_bin_next == expected_bin_next);

        // P4: The predicted Gray pointer must encode the predicted
        // binary read-pointer state.
        assert(formal_rd_ptr_gray_next == expected_gray_next);

        // Explicit hold-condition check.
        if (!formal_read_fire) begin

            assert(formal_rd_ptr_bin_next == formal_rd_ptr_bin);

        end

        // Explicit increment-condition check.
        if (formal_read_fire) begin

            assert(
                formal_rd_ptr_bin_next ==
                (formal_rd_ptr_bin + {{(PTR_WIDTH-1){1'b0}}, 1'b1})
            );

        end

    end

endmodule

`default_nettype wire
