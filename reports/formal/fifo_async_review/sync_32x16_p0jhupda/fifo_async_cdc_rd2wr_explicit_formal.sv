`default_nettype none

module fifo_async_cdc_rd2wr_explicit_formal #(
    parameter integer DATA_WIDTH = 8,
    parameter integer DEPTH = 4
) (
    input wire wr_clk, rd_clk,
    input wire wr_rst_n, rd_rst_n,
    input wire in_valid, out_ready,
    input wire [DATA_WIDTH-1:0] in_data
);
    localparam integer PW = $clog2(DEPTH) + 1;

    wire [PW-1:0] source_gray, sync1, sync2;

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .in_valid(in_valid),
        .in_ready(),
        .in_data(in_data),
        .full(),
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .out_valid(),
        .out_ready(out_ready),
        .out_data(),
        .empty(),
        .formal_rd_ptr_gray(source_gray),
        .formal_rd_ptr_gray_sync1(sync1),
        .formal_rd_ptr_gray_sync2(sync2)
    );

    reg seen_wr_edge = 1'b0;
    reg [PW-1:0] expected_sync1, expected_sync2;

    // Expected state after each destination-clock edge.
    // Stage 2 must sample the actual pre-edge stage-1 value.
    always @(posedge wr_clk) begin
        seen_wr_edge <= 1'b1;
        if (!wr_rst_n) begin
            expected_sync1 <= '0;
            expected_sync2 <= '0;
        end else begin
            expected_sync1 <= source_gray;
            expected_sync2 <= sync1;
        end
    end

    // Check continuously, including intervals with no write-clock edge.
    always @* begin
        if (seen_wr_edge) begin
            assert(sync1 == expected_sync1);
            assert(sync2 == expected_sync2);
        end
    end
endmodule

`default_nettype wire
