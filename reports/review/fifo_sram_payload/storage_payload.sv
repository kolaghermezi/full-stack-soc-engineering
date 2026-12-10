`default_nettype none
// Single symbolic address/bit projection of the selected macro's digital
// request/commit/read behavior. Other output bits remain unconstrained.
// No analog delay, metastability, pulse-width or collision timing is modeled.
module fifo_sram_storage (
 input wire wr_clk, wr_en,
 input wire [7:0] wr_addr,
 input wire [31:0] wr_data,
 input wire rd_clk, rd_en,
 input wire [7:0] rd_addr,
 output wire [31:0] rd_data,
 input wire [7:0] f_slot,
 input wire [4:0] f_bit,
 output reg f_mem_bit,
 output reg f_wen_q,
 output reg [7:0] f_waddr_q,
 output reg f_wbit_q,
 output reg f_ren_q,
 output reg [7:0] f_raddr_q,
 output reg f_return_bit
);
 (* anyseq *) reg [31:0] arbitrary_other_bits;
 (* anyseq *) reg arbitrary_other_address_bit;
 always @(posedge wr_clk) begin
  f_wen_q<=wr_en;
  f_waddr_q<=wr_addr;
  f_wbit_q<=wr_data[f_bit];
 end
 always @(negedge wr_clk)
  if(f_wen_q && f_waddr_q==f_slot) f_mem_bit<=f_wbit_q;
 always @(posedge rd_clk) begin
  f_ren_q<=rd_en;
  f_raddr_q<=rd_addr;
 end
 always @(negedge rd_clk)
  if(f_ren_q)
   f_return_bit<=f_raddr_q==f_slot ? f_mem_bit : arbitrary_other_address_bit;
 // Returned bit is retained until the next enabled falling read edge.
 // The exact controller captures it at the immediately following rising edge.
 // This functional retention convention supplies no physical timing margin.
 assign rd_data=(arbitrary_other_bits & ~(32'b1 << f_bit)) |
                ({31'b0,f_return_bit} << f_bit);
endmodule
`default_nettype wire
