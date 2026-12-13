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
  fifo_sync_tracked_formal UUT (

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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/clk#sampled$282  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/captured_once[0:0]#sampled$398  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/check_pending[0:0]#sampled$418  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/delivered_once[0:0]#sampled$388  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/expected_data[7:0]#sampled$408  = 8'b00010000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/older[2:0]#sampled$428  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/simultaneous_delivered_once[0:0]#sampled$368  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tagged_during_simultaneous[0:0]#sampled$378  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked[0:0]#sampled$448  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked_data[7:0]#sampled$438  = 8'b00010000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_tracked_formal .\sv:100$17_EN#sampled$348  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_tracked_formal .\sv:105$19_EN#sampled$320  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_tracked_formal .\sv:83$14_EN#sampled$306  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assume$fifo_sync_tracked_formal .\sv:45$11_EN#sampled$288  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_tracked_formal .\sv:83$15_Y#sampled$312  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$gt$fifo_sync_tracked_formal .\sv:105$20_Y#sampled$340  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$le$fifo_sync_tracked_formal .\sv:100$18_Y#sampled$354  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_not$fifo_sync_tracked_formal .\sv:40$36_Y#sampled$294  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$lt$fifo_sync_tracked_formal .\sv:106$22_Y#sampled$326  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/captured_once#sampled$396  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/check_pending#sampled$416  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/delivered_once#sampled$386  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_data#sampled$406  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/first_rising_edge#sampled$356  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/older#sampled$426  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/simultaneous_delivered_once#sampled$366  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tagged_during_simultaneous#sampled$376  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked#sampled$446  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked_data#sampled$436  = 8'b00000000;
    UUT.clk = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$456  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$460  = 8'b00010110;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$462  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$464  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$490  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$500  = 8'b00010000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[1:0]#sampled$470  = 2'b01;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[1:0]#sampled$480  = 2'b10;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$488  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$498  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$468  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$478  = 2'b00;
    UUT.dut.mem[2'b01] = 8'b00010100;
    UUT.dut.mem[2'b10] = 8'b00000000;
    UUT.dut.mem[2'b11] = 8'b11000110;
    UUT.dut.mem[2'b00] = 8'b01000000;

    // state 0
    UUT.in_valid = 1'b0;
    UUT.select_write = 1'b0;
    UUT.rst_n = 1'b1;
    UUT.out_ready = 1'b1;
    UUT.in_data = 8'b00000010;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 2
    if (cycle == 1) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00100000;
    end

    // state 3
    if (cycle == 2) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b11000110;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000100;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00001000;
    end

    // state 8
    if (cycle == 7) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000011;
    end

    // state 9
    if (cycle == 8) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 10
    if (cycle == 9) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 11
    if (cycle == 10) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b11000110;
    end

    // state 12
    if (cycle == 11) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00001000;
    end

    // state 13
    if (cycle == 12) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 14
    if (cycle == 13) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 15
    if (cycle == 14) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000010;
    end

    // state 16
    if (cycle == 15) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    genclock <= cycle < 16;
    cycle <= cycle + 1;
  end
endmodule
