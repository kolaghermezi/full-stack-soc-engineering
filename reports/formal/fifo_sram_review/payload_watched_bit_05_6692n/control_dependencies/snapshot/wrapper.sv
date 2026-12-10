`default_nettype none
module fifo_sram_control_formal #(parameter integer DEPTH=16);
 (* anyseq *) reg wr_clk, rd_clk;
 (* anyseq *) reg in_valid, out_ready;
 (* anyseq *) reg [31:0] in_data;
 wire in_ready, out_valid, full, empty;
 wire [31:0] out_data;
 reg past_valid=0;
 reg wr_rise_seen=0, rd_rise_seen=0, wr_fall_seen=0, rd_fall_seen=0;
 reg initialized=0;
 always @($global_clock) begin
  past_valid<=1;
  if(!past_valid) begin assume(!wr_clk); assume(!rd_clk); end
  if(past_valid && !initialized) begin
   if($rose(wr_clk)) wr_rise_seen<=1;
   if($rose(rd_clk)) rd_rise_seen<=1;
   if($fell(wr_clk) && wr_rise_seen) wr_fall_seen<=1;
   if($fell(rd_clk) && rd_rise_seen) rd_fall_seen<=1;
   if(wr_fall_seen && rd_fall_seen) initialized<=1;
  end
  if(!initialized) begin assume(!in_valid); assume(!out_ready); end
 end
 // Independent clocks may stop, vary their rates or have coincident edges.
 // No fairness assumption is used in the safety proof. Coordinated reset
 // remains asserted until each domain samples it and a falling edge follows.

 // Assert reset-history consistency; do not assume it.
 always @* begin
  assert(!wr_fall_seen || wr_rise_seen);
  assert(!rd_fall_seen || rd_rise_seen);
  assert(!initialized || (wr_rise_seen && rd_rise_seen &&
                          wr_fall_seen && rd_fall_seen));
 end
 fifo_async_sram #(.DEPTH(DEPTH)) dut (
  .f_wr_reset_seen(wr_rise_seen), .f_rd_reset_seen(rd_rise_seen),
  .f_wr_fall_seen(wr_fall_seen),
 .wr_clk(wr_clk), .wr_rst_n(initialized), .in_valid(in_valid),
  .in_ready(in_ready), .in_data(in_data), .full(full),
  .rd_clk(rd_clk), .rd_rst_n(initialized), .out_valid(out_valid),
  .out_ready(out_ready), .out_data(out_data), .empty(empty)
 );
`ifdef GUIDED_COVER
 // COVER ONLY: one reachable fill/full/drain scenario, not a clock-ratio
 // restriction on the separate independent-clock safety proofs.
 reg [1:0] phase=0;
 reg full_seen=0;
 always @($global_clock) begin
  phase<=phase+1'b1;
  assume(wr_clk==phase[0]);
  assume(rd_clk==phase[1]);
  if(initialized && full) full_seen<=1;
  if(initialized) begin
   assume(in_valid==!full_seen);
   assume(out_ready==full_seen);
  end
 end
`endif
endmodule
`default_nettype wire
