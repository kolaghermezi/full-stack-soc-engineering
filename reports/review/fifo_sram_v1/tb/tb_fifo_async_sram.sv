`timescale 1ns/1ps
module tb_fifo_async_sram;
 parameter integer DEPTH=16, WH=5, RH=7;
 reg wr_clk=0,rd_clk=0,wr_rst_n=0,rd_rst_n=0;
 always #WH wr_clk=~wr_clk;
 initial begin #0.25; forever #RH rd_clk=~rd_clk; end
 reg in_valid=0,out_ready=0;
 reg [31:0] in_data=0;
 wire in_ready,out_valid,full,empty;
 wire [31:0] out_data;
 fifo_async_sram #(.DEPTH(DEPTH)) dut(.*);
 reg [31:0] expected[0:65535];
 integer writes=0,reads=0,mode=0,checks=0,epoch=0;
 reg blocked=0,stalled=0;
 reg [31:0] stalled_data=0,rngw=32'h1a2b3c4d,rngr=32'hc001d00d;
 function [31:0] step(input [31:0] x);
  reg [31:0] y;
  begin y=x^(x<<13); y=y^(y>>17); step=y^(y<<5); end
 endfunction
 always @(posedge wr_clk) begin
  if(!wr_rst_n) begin writes=0;blocked=0; end
  else begin
   blocked=in_valid && !in_ready;
   if(in_valid && in_ready) begin
    if(writes>=65536) $fatal(1,"Scoreboard capacity");
    expected[writes]=in_data;writes=writes+1;
    if(writes-reads>DEPTH) $fatal(1,"Capacity exceeded");
    checks=checks+1;
   end
  end
 end
 always @(negedge wr_clk) begin
  rngw=step(rngw);
  if(!wr_rst_n || mode==0 || (mode==2 && !blocked)) begin in_valid=0;in_data=0;end
  else if(!blocked) begin
   in_valid=(mode==1 && writes<DEPTH) || (mode==3 && rngw[7:0]<180);
   in_data=32'hbeef0000 ^ writes ^ (epoch<<24);
  end
 end
 always @(negedge rd_clk) begin
  rngr=step(rngr);
  out_ready=rd_rst_n && (mode==2 || (mode==3 && rngr[7:0]<140));
 end
 always @(posedge rd_clk) begin
  if(!rd_rst_n) begin reads=0;stalled=0; end
  else begin
   if(stalled && (!out_valid || out_data!==stalled_data))
    $fatal(1,"Stalled output changed");
   if(out_valid && out_ready) begin
    if(reads>=writes) $fatal(1,"Read without accepted write");
    if(out_data!==expected[reads])
     $fatal(1,"Payload mismatch at %0d: got %h expected %h",reads,out_data,expected[reads]);
    reads=reads+1;checks=checks+1;
   end
   stalled=out_valid && !out_ready;stalled_data=out_data;
   if(empty!==!out_valid) $fatal(1,"Output-empty contract");
  end
 end
 task reset_epoch;
  begin
   mode=0;
   // Block transfers before asserting the coordinated destructive reset.
   repeat(3) @(negedge wr_clk);
   repeat(3) @(negedge rd_clk);
   wr_rst_n=0;rd_rst_n=0;
   repeat(3) @(negedge wr_clk);
   repeat(3) @(negedge rd_clk);
   #0.1;epoch=epoch+1;wr_rst_n=1;rd_rst_n=1;
  end
 endtask
 initial begin
  reset_epoch();
  mode=1;wait(writes==DEPTH);
  repeat(12) @(negedge wr_clk);
  if(!full || writes!=DEPTH) $fatal(1,"Full capacity/rejection");
  mode=2;wait(reads==DEPTH);
  repeat(8) @(negedge rd_clk);
  if(!empty) $fatal(1,"Drain failed");
  mode=3;repeat(2500) @(negedge wr_clk);
  mode=2;wait(!in_valid);repeat(2) @(negedge wr_clk);
  wait(reads==writes);repeat(8) @(negedge rd_clk);
  if(!empty) $fatal(1,"Random final drain");
  // Reset while prefetched data is stalled: old contents are discarded.
  reset_epoch();mode=1;wait(writes==DEPTH);wait(out_valid);
  reset_epoch();
  if(!empty || writes!=0 || reads!=0) $fatal(1,"Flush state");
  mode=3;repeat(400) @(negedge wr_clk);
  mode=2;wait(!in_valid);repeat(2) @(negedge wr_clk);
  wait(reads==writes);repeat(8) @(negedge rd_clk);
  if(!empty || reads!=writes) $fatal(1,"Final drain incomplete");
  $display("PASS depth=%0d wr_period=%0d rd_period=%0d writes=%0d reads=%0d checks=%0d",DEPTH,2*WH,2*RH,writes,reads,checks);
  $finish;
 end
 initial begin #2000000; $fatal(1,"Timeout");end
endmodule
