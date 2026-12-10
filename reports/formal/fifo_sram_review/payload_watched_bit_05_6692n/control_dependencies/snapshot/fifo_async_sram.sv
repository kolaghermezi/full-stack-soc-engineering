`timescale 1ns/1ps
`default_nettype none
// New candidate, not the previously qualified fifo_async implementation.
// Fixed physical width/depth 32x256, logical depth power-of-two 4..256.
module fifo_async_sram #(parameter integer DEPTH=16) (
`ifdef USE_POWER_PINS
 inout wire vccd1, vssd1,
`endif
 input wire wr_clk, wr_rst_n,
 input wire f_wr_reset_seen, f_rd_reset_seen, f_wr_fall_seen,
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
 wire [1:0] f_read_state;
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
  .f_state(f_read_state),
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
 // CONTROL-ONLY instrumentation in an isolated source copy.
 function [PW-1:0] f_ungray(input [PW-1:0] value);
  integer k;
  begin
   f_ungray[PW-1]=value[PW-1];
   for(k=PW-2;k>=0;k=k-1)
    f_ungray[k]=f_ungray[k+1]^value[k];
  end
 endfunction
 wire [PW-1:0] f_occupancy=wr_reserve_bin-rd_consume_bin;
 wire [PW-1:0] f_committed_occupancy=f_committed-rd_consume_bin;
 wire [PW-1:0] f_published_occupancy=f_ungray(wr_publish_gray)-rd_consume_bin;
 wire [PW-1:0] f_visible_occupancy=f_ungray(wr_gray_sync2)-rd_consume_bin;
 wire [PW-1:0] f_writer_view=wr_reserve_bin-f_ungray(rd_gray_sync2);
 reg [PW-1:0] f_committed;
 // Selected macro commits the request captured on the previous rising edge
 // at the intervening falling edge. This is a digital ownership frontier,
 // not an analog completion-time or pulse-width model.
 always @(negedge wr_clk)
  if(!wr_rst_n) f_committed<=0;
  else f_committed<=wr_reserve_bin;

 always @* if(wr_rst_n && rd_rst_n) begin
  assert(f_occupancy<=DEPTH);
  assert(f_committed_occupancy<=f_occupancy);
  assert(f_published_occupancy<=f_committed_occupancy);
  assert(f_visible_occupancy<=f_published_occupancy);
  assert(f_writer_view<=DEPTH);
  assert(!write_fire || f_occupancy<DEPTH);
  assert(!rd_en || (f_visible_occupancy!=0 && f_committed_occupancy!=0));
  assert(!out_valid || (f_visible_occupancy!=0 && f_committed_occupancy!=0));
  assert(!consume || f_occupancy!=0);
  assert(!(write_fire && (rd_en || out_valid)) || wr_addr!=rd_addr);
  assert(empty==!out_valid);
 end

 reg f_pending;
 reg [7:0] f_request_addr;
 reg f_stalled;
 reg [31:0] f_stalled_data;
 always @(posedge rd_clk) begin
  if(!rd_rst_n) begin
   f_pending<=0; f_request_addr<=0;
   f_stalled<=0; f_stalled_data<=0;
  end else begin
   assert(!rd_en || !f_pending);
   assert(!consume || f_pending);
   assert(!out_valid || f_pending);
   assert(!f_pending || rd_addr==f_request_addr);
   if(f_stalled) begin assert(out_valid); assert(out_data==f_stalled_data); end
   if(rd_en) begin f_pending<=1; f_request_addr<=rd_addr; end
   if(consume) f_pending<=0;
   f_stalled<=out_valid && !out_ready;
   f_stalled_data<=out_data;
  end
 end

 reg f_full_seen, f_delivered;
 always @($global_clock) begin
  if(!wr_rst_n || !rd_rst_n) begin f_full_seen<=0; f_delivered<=0; end
  else begin
   if(full) f_full_seen<=1;
   if($rose(rd_clk) && consume) f_delivered<=1;
   cover(f_full_seen && f_delivered && f_occupancy==0 && !out_valid);
  end
 end

 // Additional lemmas are assertions, never assumed dependencies.
 // Ages are modulo 2*DEPTH and anchored to the current reserved pointer.
 wire [PW-1:0] f_age_commit=wr_reserve_bin-f_committed;
 wire [PW-1:0] f_age_publish=wr_reserve_bin-f_ungray(wr_publish_gray);
 wire [PW-1:0] f_age_w1=wr_reserve_bin-f_ungray(wr_gray_sync1);
 wire [PW-1:0] f_age_w2=wr_reserve_bin-f_ungray(wr_gray_sync2);
 wire [PW-1:0] f_age_read=wr_reserve_bin-rd_consume_bin;
 wire [PW-1:0] f_age_r1=wr_reserve_bin-f_ungray(rd_gray_sync1);
 wire [PW-1:0] f_age_r2=wr_reserve_bin-f_ungray(rd_gray_sync2);
 reg f_last_wr_level=0;
 always @($global_clock) f_last_wr_level<=wr_clk;

 always @* begin
  // The wrapper's reset-history flags become true only after those edges
  // actually occur. These implications close the reset-prefix induction gap.
  if(!wr_rst_n && f_wr_reset_seen) begin
   assert(wr_reserve_bin==0);
   assert(wr_publish_gray==0);
   assert(!full_q);
   assert(rd_gray_sync1==0 && rd_gray_sync2==0);
  end
  if(!rd_rst_n && f_rd_reset_seen) begin
   assert(rd_consume_bin==0 && rd_consume_gray==0);
   assert(wr_gray_sync1==0 && wr_gray_sync2==0);
   assert(f_read_state==0);
   assert(!f_pending && !f_stalled);
  end
  if(!wr_rst_n && f_wr_fall_seen) assert(f_committed==0);

  if(wr_rst_n && rd_rst_n) begin
   assert(rd_consume_gray==((rd_consume_bin>>1)^rd_consume_bin));
   // ordered frontiers, including both intermediate synchronizer stages
   assert(f_age_commit<=f_age_publish);
   assert(f_age_publish<=f_age_w1);
   assert(f_age_w1<=f_age_w2);
   assert(f_age_w2<=f_age_read);
   assert(f_age_read<=f_age_r1);
   assert(f_age_r1<=f_age_r2);
   assert(f_age_r2<=DEPTH);
   assert(f_age_publish<=1);
   // Reserve-to-commit gap closes on each falling write edge.
   if(!wr_clk) assert(f_committed==wr_reserve_bin);
   // FULL may conservatively linger after a synchronized consume update.
   assert(full_q || f_age_r2<DEPTH);
   assert(f_read_state<=2);
   assert(f_pending==(f_read_state!=0));
   assert(!f_pending || rd_addr==f_request_addr);
   assert(!(write_fire && f_pending) || wr_addr!=rd_addr);
   assert(f_read_state==0 || f_visible_occupancy!=0);
   assert(!f_stalled || (out_valid && out_data==f_stalled_data));
  end
 end

endmodule
`default_nettype wire
