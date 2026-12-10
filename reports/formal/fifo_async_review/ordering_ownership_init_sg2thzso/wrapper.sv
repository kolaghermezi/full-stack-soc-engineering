`default_nettype none
module fifo_async_order_v2 #(
    parameter integer DATA_WIDTH=32, DEPTH=16
)(
    input wire wr_clk,rd_clk,wr_rst_n,rd_rst_n,in_valid,out_ready,
    input wire [DATA_WIDTH-1:0] in_data
);
    fifo_async #(.DATA_WIDTH(DATA_WIDTH),.DEPTH(DEPTH)) dut (
        .wr_clk(wr_clk),.rd_clk(rd_clk),.wr_rst_n(wr_rst_n),.rd_rst_n(rd_rst_n),
        .in_valid(in_valid),.in_data(in_data),.in_ready(),.full(),
        .out_ready(out_ready),.out_valid(),.out_data(),.empty()
    );
endmodule
`default_nettype wire
