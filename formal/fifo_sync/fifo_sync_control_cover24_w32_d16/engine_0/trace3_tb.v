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
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_read_count#sampled$602  = 5'b10000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_write_count#sampled$612  = 5'b01000;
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
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$664  = 32'b00000000000000000000000000010000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$634  = 4'b1100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$644  = 4'b1100;
    UUT.dut.mem[4'b1100] = 32'b00000000000000000000000000000000;
    UUT.dut.mem[4'b0000] = 32'b00000000000000000000000000001000;
    UUT.dut.mem[4'b0001] = 32'b10000000001000000000001010010000;
    UUT.dut.mem[4'b0010] = 32'b00000000000000000001000000000000;
    UUT.dut.mem[4'b0011] = 32'b00000000000001000000010000001000;
    UUT.dut.mem[4'b0100] = 32'b00000000000000000000000000001000;
    UUT.dut.mem[4'b0101] = 32'b00000000000000000010001000000001;
    UUT.dut.mem[4'b0110] = 32'b00010000000001000000000001000000;
    UUT.dut.mem[4'b0111] = 32'b00000010000000000101010010000011;
    UUT.dut.mem[4'b1000] = 32'b10110000001000010001000010001010;
    UUT.dut.mem[4'b1001] = 32'b00000000001000000001000000001010;
    UUT.dut.mem[4'b1010] = 32'b01000000001100000010000110001000;
    UUT.dut.mem[4'b1011] = 32'b00000000000001000000000000000000;
    UUT.dut.mem[4'b1101] = 32'b00000000000000000000000000000001;
    UUT.dut.mem[4'b1110] = 32'b00000000000010000000000000000000;
    UUT.dut.mem[4'b1111] = 32'b00000000000000000000000000000000;

    // state 0
    UUT.in_valid = 1'b1;
    UUT.in_data = 32'b00000000000000000100000000000000;
    UUT.rst_n = 1'b0;
    UUT.out_ready = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10000000001000000000001010010000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10000000001000000000001010010000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000001000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 8
    if (cycle == 7) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000001000000010000001000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000001000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000001000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
    end

    // state 12
    if (cycle == 11) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000010001000000001;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 13
    if (cycle == 12) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000010000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
    end

    // state 14
    if (cycle == 13) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00010000000001000000000001000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 16
    if (cycle == 15) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000010000000000101010010000011;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 17
    if (cycle == 16) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 18
    if (cycle == 17) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10110000001000010001000010001010;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 19
    if (cycle == 18) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 20
    if (cycle == 19) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000001000000001000000001010;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 21
    if (cycle == 20) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000100000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 22
    if (cycle == 21) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b01000000001100000010000110001000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 23
    if (cycle == 22) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 24
    if (cycle == 23) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000001000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 25
    if (cycle == 24) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00100000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
    end

    // state 26
    if (cycle == 25) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 27
    if (cycle == 26) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000001000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
    end

    // state 28
    if (cycle == 27) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000001;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 29
    if (cycle == 28) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 30
    if (cycle == 29) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000010000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 31
    if (cycle == 30) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000001000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 32
    if (cycle == 31) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 33
    if (cycle == 32) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 34
    if (cycle == 33) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10000000001000000000001010010000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 35
    if (cycle == 34) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    // state 36
    if (cycle == 35) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b10000000100000110001001001000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 37
    if (cycle == 36) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
    end

    // state 38
    if (cycle == 37) begin
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 32'b00000000010000100000001000000000;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
    end

    // state 39
    if (cycle == 38) begin
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 32'b00000000000000000000000000000000;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
    end

    genclock <= cycle < 39;
    cycle <= cycle + 1;
  end
endmodule
