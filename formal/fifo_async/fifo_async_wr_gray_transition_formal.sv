`default_nettype none

// Phase 10A-2a: prove the write-pointer REGISTER TRANSITION.
// This harness deliberately does not assume that the initial binary and Gray
// pointers agree. It checks what the DUT registers after each write-clock edge.
module fifo_async_wr_gray_formal #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH = 4
)(
    input logic                  wr_clk,
    input logic                  wr_rst_n,
    input logic                  in_valid,
    input logic [DATA_WIDTH-1:0] in_data,
    input logic                  rd_clk,
    input logic                  rd_rst_n,
    input logic                  out_ready
);

    localparam int unsigned PTR_WIDTH = $clog2(DEPTH) + 1;

    // Standard FIFO outputs.
    logic in_ready;
    logic full;
    logic out_valid;
    logic [DATA_WIDTH-1:0] out_data;
    logic empty;

    // These observation signals are exported by fifo_async under FORMAL.
    logic [PTR_WIDTH-1:0] formal_wr_ptr_bin;
    logic [PTR_WIDTH-1:0] formal_wr_ptr_gray;
    logic formal_write_fire;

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
        .formal_wr_ptr_bin(formal_wr_ptr_bin),
        .formal_wr_ptr_gray(formal_wr_ptr_gray),
        .formal_write_fire(formal_write_fire)
    );

    function automatic logic [PTR_WIDTH-1:0] bin_to_gray(
        input logic [PTR_WIDTH-1:0] binary_value
    );
        bin_to_gray = binary_value ^ (binary_value >> 1);
    endfunction

    // Record that at least one wr_clk edge has occurred, so $past(...) is valid.
    logic wr_past_valid;
    initial wr_past_valid = 1'b0;

    always @(posedge wr_clk) begin
        if (!wr_past_valid) begin
            // Synchronous reset is applied on the first sampled write edge.
            assume (!wr_rst_n);
        end
        wr_past_valid <= 1'b1;
    end

    // PROPERTY 1: the state seen on this edge is the state REGISTERED by the
    // preceding write-clock edge (when prior write-clock history exists).
    // The reset branch is checked separately from ordinary pointer progression.
    always @(posedge wr_clk) begin
        if (wr_past_valid) begin
            if (!$past(wr_rst_n)) begin
                assert (formal_wr_ptr_bin == '0);
                assert (formal_wr_ptr_gray == '0);
            end else begin
                // Binary pointer increments exactly once for an accepted write.
                assert (
                    formal_wr_ptr_bin ==
                    ($past(formal_wr_ptr_bin) +
                     {{(PTR_WIDTH-1){1'b0}}, $past(formal_write_fire)})
                );

                // Regardless of the previous Gray value, the new Gray register
                // must be the encoding of the new binary register.
                assert (
                    formal_wr_ptr_gray == bin_to_gray(formal_wr_ptr_bin)
                );
            end
        end
    end

endmodule

`default_nettype wire
