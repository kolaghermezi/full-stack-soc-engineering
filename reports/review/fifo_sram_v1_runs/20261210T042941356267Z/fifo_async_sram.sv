`timescale 1ns/1ps
`default_nettype none
// New candidate, not the previously qualified fifo_async implementation.
// Fixed physical width/depth 32x256, logical depth power-of-two 4..256.
module fifo_async_sram #(parameter integer DEPTH=16) (
`ifdef USE_POWER_PINS
 inout wire vccd1, vssd1,
`endif
 input wire wr_clk, wr_rst_n,
 input wire in_valid,
 output wire in_ready,
 input wire [31:0] in_data,
 output wire full,
 input wire rd_clk, rd_rst_n,
 output wire out_valid,
 input wire out_ready,
 output wire [31:0] out_data,
 output wire empty
);
 localparam integer AW=$clog2(DEPTH), PW=AW+1;
 localparam [PW-1:0] FULL_XOR=(1 << (PW-1)) | (1 << (PW-2));
 initial begin
  if(DEPTH<4 || DEPTH>256 || (DEPTH & (DEPTH-1))!=0)
   $fatal(1,"DEPTH must be power-of-two 4..256; physical macro is 32x256");
 end
 reg [PW-1:0] wr_reserve_bin, wr_publish_gray;
 reg [PW-1:0] rd_consume_bin, rd_consume_gray;
 (* ASYNC_REG="TRUE" *) reg [PW-1:0] rd_gray_sync1, rd_gray_sync2;
 (* ASYNC_REG="TRUE" *) reg [PW-1:0] wr_gray_sync1, wr_gray_sync2;
 reg full_q;
 wire write_fire=wr_rst_n && in_valid && in_ready;
 wire consume;
 wire [PW-1:0] wr_next=wr_reserve_bin + {{(PW-1){1'b0}},write_fire};
 wire [PW-1:0] wr_next_gray=(wr_next >> 1)^wr_next;
 wire [PW-1:0] rd_next=rd_consume_bin + {{(PW-1){1'b0}},consume};
 wire storage_empty=(rd_consume_gray==wr_gray_sync2);
 wire rd_en;
 wire [7:0] rd_addr;
 wire [31:0] rd_data;
 wire [7:0] wr_addr={{(8-AW){1'b0}},wr_reserve_bin[AW-1:0]};
 wire [7:0] head_addr={{(8-AW){1'b0}},rd_consume_bin[AW-1:0]};
 assign full=full_q;
 assign in_ready=wr_rst_n && !full_q;
 // External EMPTY means no deliverable output, including pending fetch.
 // Capacity/ownership use consumed pointers, not this flag or the fetch request.
 assign empty=!out_valid;
 always @(posedge wr_clk) begin
  if(!wr_rst_n) begin
   wr_reserve_bin<=0; wr_publish_gray<=0; full_q<=0;
   rd_gray_sync1<=0; rd_gray_sync2<=0;
  end else begin
   rd_gray_sync1<=rd_consume_gray; rd_gray_sync2<=rd_gray_sync1;
   wr_reserve_bin<=wr_next;
   full_q<=(wr_next_gray == (rd_gray_sync2 ^ FULL_XOR));
   // Previous accepted write has passed the intervening falling write edge.
   // Publish reserved pointer one cycle later, never wr_next immediately.
   wr_publish_gray<=(wr_reserve_bin >> 1)^wr_reserve_bin;
  end
 end
 always @(posedge rd_clk) begin
  if(!rd_rst_n) begin
   rd_consume_bin<=0; rd_consume_gray<=0;
   wr_gray_sync1<=0; wr_gray_sync2<=0;
  end else begin
   wr_gray_sync1<=wr_publish_gray; wr_gray_sync2<=wr_gray_sync1;
   rd_consume_bin<=rd_next; rd_consume_gray<=(rd_next >> 1)^rd_next;
  end
 end
 fifo_sram_read_ctrl u_read (
  .rd_clk(rd_clk), .rd_rst_n(rd_rst_n), .storage_empty(storage_empty),
  .head_addr(head_addr), .mem_read_en(rd_en), .mem_read_addr(rd_addr),
  .mem_read_data(rd_data), .out_valid(out_valid), .out_ready(out_ready),
  .out_data(out_data), .consume(consume)
 );
 fifo_sram_storage u_storage (
`ifdef USE_POWER_PINS
  .vccd1(vccd1), .vssd1(vssd1),
`endif
  .wr_clk(wr_clk), .wr_en(write_fire), .wr_addr(wr_addr), .wr_data(in_data),
  .rd_clk(rd_clk), .rd_en(rd_en), .rd_addr(rd_addr), .rd_data(rd_data)
 );
endmodule
`default_nettype wire
