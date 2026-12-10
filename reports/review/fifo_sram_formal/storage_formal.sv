`default_nettype none
// CONTROL ABSTRACTION ONLY. Read payload is unconstrained at every formal
// step; no data, timing, memory-content, or payload-order property is claimed.
module fifo_sram_storage (
 input wire wr_clk, wr_en,
 input wire [7:0] wr_addr,
 input wire [31:0] wr_data,
 input wire rd_clk, rd_en,
 input wire [7:0] rd_addr,
 output wire [31:0] rd_data
);
 (* anyseq *) reg [31:0] arbitrary_read_data;
 assign rd_data=arbitrary_read_data;
endmodule
`default_nettype wire
