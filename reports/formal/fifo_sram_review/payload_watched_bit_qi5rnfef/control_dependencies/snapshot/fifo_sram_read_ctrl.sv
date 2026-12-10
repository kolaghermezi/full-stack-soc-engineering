`timescale 1ns/1ps
`default_nettype none
// One request outstanding. Macro request at rising edge R; returned data
// must meet setup/hold at rising edge R+1 (the macro reads on falling R).
module fifo_sram_read_ctrl (
 input wire rd_clk, rd_rst_n, storage_empty,
 input wire [7:0] head_addr,
 output wire mem_read_en,
 output wire [7:0] mem_read_addr,
 input wire [31:0] mem_read_data,
 output wire out_valid,
 input wire out_ready,
 output wire [31:0] out_data,
 output wire [1:0] f_state,
 output wire consume
);
 localparam [1:0] IDLE=0, WAIT_DATA=1, HOLD=2;
 reg [1:0] state;
 assign f_state=state;
 reg [31:0] data_q;
 assign mem_read_en=rd_rst_n && state==IDLE && !storage_empty;
 assign mem_read_addr=head_addr;
 assign out_valid=rd_rst_n && state==HOLD;
 assign out_data=data_q;
 assign consume=out_valid && out_ready;
 always @(posedge rd_clk) begin
  if (!rd_rst_n) begin state<=IDLE; data_q<=0; end
  else case(state)
   IDLE: if(mem_read_en) state<=WAIT_DATA;
   WAIT_DATA: begin data_q<=mem_read_data; state<=HOLD; end
   HOLD: if(consume) state<=IDLE;
   default: begin state<=IDLE; data_q<=0; end
  endcase
 end
endmodule
`default_nettype wire
