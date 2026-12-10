`timescale 1ns/1ps
`default_nettype none
// Port 0 used only for writes; port 1 used only for reads.
// Pin names and polarities match the supplied macro, not the alternate alias.
module fifo_sram_storage (
`ifdef USE_POWER_PINS
 inout wire vccd1, vssd1,
`endif
 input wire wr_clk, wr_en,
 input wire [7:0] wr_addr,
 input wire [31:0] wr_data,
 input wire rd_clk, rd_en,
 input wire [7:0] rd_addr,
 output wire [31:0] rd_data
);
 wire [31:0] unused_dout0;
 sky130_sram_1kbyte_1rw1r_32x256_8
`ifndef SYNTHESIS
 #(.VERBOSE(0))
`endif
 u_mem (
`ifdef USE_POWER_PINS
 .vccd1(vccd1), .vssd1(vssd1),
`endif
 .clk0(wr_clk), .csb0(!wr_en), .web0(1'b0), .wmask0(4'b1111),
 .addr0(wr_addr), .din0(wr_data), .dout0(unused_dout0),
 .clk1(rd_clk), .csb1(!rd_en), .addr1(rd_addr), .dout1(rd_data)
 );
endmodule
`default_nettype wire
