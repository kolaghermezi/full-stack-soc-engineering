`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  fifo_sync_formal UUT (

  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/clk#sampled$300  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_read_count[1:0]#sampled$586  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_write_count[1:0]#sampled$596  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_formal_split_w8_d1_cover .\sv:341$17_EN#sampled$306  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w8_d1_cover .\sv:594$85_Y#sampled$326  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w8_d1_cover .\sv:601$89_Y#sampled$312  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:409$1$0#sampled$574  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:433$2$0#sampled$564  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:433$3$0#sampled$554  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:439$4$0#sampled$544  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:449$5$0#sampled$534  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:459$6$0#sampled$524  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d1_cover .\sv:468$7$0#sampled$514  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/f_past_valid#sampled$504  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_read_count#sampled$584  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_write_count#sampled$594  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$340  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$516  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/read_fire#sampled$566  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rst_n#sampled$576  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/write_fire#sampled$556  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$506  = 1'b0;
    UUT.clk = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$604  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$608  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$612  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[0:0]#sampled$618  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$628  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$616  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$626  = 8'b00000000;
    UUT.dut.mem[1'b0] = 8'b00000000;

    // state 0
    UUT.in_valid = 1'b0;
    UUT.in_data = 8'b00000000;
    UUT.rst_n = 1'b0;
    UUT.out_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000001;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00001000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00001110;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00001000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    genclock <= cycle < 11;
    cycle <= cycle + 1;
  end
endmodule
