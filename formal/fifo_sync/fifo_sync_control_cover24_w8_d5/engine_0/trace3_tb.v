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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/clk#sampled$304  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_read_count[2:0]#sampled$604  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_write_count[2:0]#sampled$614  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_formal_split_w8_d5 .\sv:341$17_EN#sampled$310  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w8_d5 .\sv:590$82_Y#sampled$344  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w8_d5 .\sv:594$87_Y#sampled$330  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w8_d5 .\sv:601$91_Y#sampled$316  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:409$1$0#sampled$592  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:433$2$0#sampled$582  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:433$3$0#sampled$572  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:439$4$0#sampled$562  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:449$5$0#sampled$552  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:459$6$0#sampled$542  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w8_d5 .\sv:468$7$0#sampled$532  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/f_past_valid#sampled$522  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_read_count#sampled$602  = 3'b100;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_write_count#sampled$612  = 3'b100;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$358  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$534  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/read_fire#sampled$584  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rst_n#sampled$594  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/write_fire#sampled$574  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$524  = 1'b0;
    UUT.clk = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$622  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$626  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$628  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$630  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$656  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$666  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[2:0]#sampled$636  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[2:0]#sampled$646  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$654  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$664  = 8'b00001001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$634  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$644  = 3'b000;
    UUT.dut.mem[3'b000] = 8'b00001000;
    UUT.dut.mem[3'b001] = 8'b00000000;
    UUT.dut.mem[3'b010] = 8'b00000000;
    UUT.dut.mem[3'b011] = 8'b00000000;
    UUT.dut.mem[3'b100] = 8'b00000000;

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
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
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
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000100;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10000000;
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
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00100000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 12
    if (cycle == 11) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 13
    if (cycle == 12) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00001000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 14
    if (cycle == 13) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00001000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00010000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 16
    if (cycle == 15) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 17
    if (cycle == 16) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    genclock <= cycle < 17;
    cycle <= cycle + 1;
  end
endmodule
