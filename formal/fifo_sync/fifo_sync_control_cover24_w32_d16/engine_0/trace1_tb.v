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
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_read_count[4:0]#sampled$604  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_write_count[4:0]#sampled$614  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_formal_split_w32_d16 .\sv:341$17_EN#sampled$310  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w32_d16 .\sv:590$82_Y#sampled$344  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w32_d16 .\sv:594$87_Y#sampled$330  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal_split_w32_d16 .\sv:601$91_Y#sampled$316  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:409$1$0#sampled$592  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:433$2$0#sampled$582  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:433$3$0#sampled$572  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:439$4$0#sampled$562  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:449$5$0#sampled$552  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:459$6$0#sampled$542  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal_split_w32_d16 .\sv:468$7$0#sampled$532  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/f_past_valid#sampled$522  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_read_count#sampled$602  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_write_count#sampled$612  = 5'b00010;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$358  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$534  = 5'b00000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/read_fire#sampled$584  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rst_n#sampled$594  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/write_fire#sampled$574  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$524  = 1'b0;
    UUT.clk = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$622  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$626  = 32'b00000000000000000000000000000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$628  = 4'b0000;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$630  = 32'b00000000000000000000000000000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[4:0]#sampled$656  = 5'b00000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[31:0]#sampled$666  = 32'b00000000000000000000000000000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[3:0]#sampled$636  = 4'b0000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[3:0]#sampled$646  = 4'b0000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$654  = 5'b00000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$664  = 32'b00000000000000000000000000000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$634  = 4'b0000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$644  = 4'b0000;
    UUT.dut.mem[4'b0000] = 32'b00000000000000000000000000000100;
    UUT.dut.mem[4'b0001] = 32'b00000000000000000000000000000000;

    // state 0
    UUT.in_valid = 1'b1;
    UUT.in_data = 32'b00000000010000000000000000000000;
    UUT.rst_n = 1'b0;
    UUT.out_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000001;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000100000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    genclock <= cycle < 7;
    cycle <= cycle + 1;
  end
endmodule
