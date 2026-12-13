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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/clk#sampled$299  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/captured_once[0:0]#sampled$513  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/check_pending[0:0]#sampled$533  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/delivered_once[0:0]#sampled$503  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/expected_data[7:0]#sampled$523  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/older[2:0]#sampled$543  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/simultaneous_delivered_once[0:0]#sampled$483  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tagged_during_simultaneous[0:0]#sampled$493  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked[0:0]#sampled$563  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked_addr[2:0]#sampled$573  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked_data[7:0]#sampled$553  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_tracked_formal_instrumented_w8_d5 .\sv:106$17_EN#sampled$305  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assume$fifo_sync_tracked_formal_instrumented_w8_d5 .\sv:51$11_EN#sampled$333  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_tracked_formal_instrumented_w8_d5 .\sv:157$45_Y#sampled$325  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_not$fifo_sync_tracked_formal_instrumented_w8_d5 .\sv:46$50_Y#sampled$339  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/captured_once#sampled$511  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/check_pending#sampled$531  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/delivered_once#sampled$501  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_data#sampled$521  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/first_rising_edge#sampled$471  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/older#sampled$541  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/simultaneous_delivered_once#sampled$311  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/simultaneous_delivered_once#sampled$481  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tagged_during_simultaneous#sampled$491  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked#sampled$561  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked_addr#sampled$571  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked_data#sampled$551  = 8'b00000000;
    UUT.clk = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$581  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$585  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$587  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$589  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$615  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$625  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[2:0]#sampled$595  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[2:0]#sampled$605  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$613  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$623  = 8'b00100000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$593  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$603  = 3'b000;
    UUT.dut.mem[3'b001] = 8'b00000000;
    UUT.dut.mem[3'b000] = 8'b00000001;
    UUT.dut.mem[3'b010] = 8'b00000000;

    // state 0
    UUT.in_valid = 1'b1;
    UUT.select_write = 1'b0;
    UUT.rst_n = 1'b0;
    UUT.out_ready = 1'b1;
    UUT.in_data = 8'b00000010;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000001;
    end

    // state 2
    if (cycle == 1) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 3
    if (cycle == 2) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000010;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b01000000;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b1;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000001;
    end

    // state 8
    if (cycle == 7) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000001;
    end

    // state 9
    if (cycle == 8) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    genclock <= cycle < 9;
    cycle <= cycle + 1;
  end
endmodule
