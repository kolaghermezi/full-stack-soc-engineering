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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/clk#sampled$287  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/captured_once[0:0]#sampled$473  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/check_pending[0:0]#sampled$493  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/delivered_once[0:0]#sampled$463  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/expected_data[7:0]#sampled$483  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/older[2:0]#sampled$503  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/simultaneous_delivered_once[0:0]#sampled$443  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tagged_during_simultaneous[0:0]#sampled$453  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked[0:0]#sampled$523  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked_addr[1:0]#sampled$533  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/tracked_data[7:0]#sampled$513  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_tracked_formal_instrumented .\sv:106$17_EN#sampled$293  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assume$fifo_sync_tracked_formal_instrumented .\sv:51$11_EN#sampled$321  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_tracked_formal_instrumented .\sv:152$39_Y#sampled$313  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_not$fifo_sync_tracked_formal_instrumented .\sv:46$44_Y#sampled$327  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/captured_once#sampled$471  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/check_pending#sampled$491  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/delivered_once#sampled$461  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_data#sampled$481  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/first_rising_edge#sampled$431  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/older#sampled$501  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/simultaneous_delivered_once#sampled$299  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/simultaneous_delivered_once#sampled$441  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tagged_during_simultaneous#sampled$451  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked#sampled$521  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked_addr#sampled$531  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/tracked_data#sampled$511  = 8'b00000000;
    UUT.clk = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$541  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$545  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$547  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$549  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$575  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$585  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[1:0]#sampled$555  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[1:0]#sampled$565  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$573  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$583  = 8'b00100000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$553  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$563  = 2'b01;
    UUT.dut.mem[2'b00] = 8'b00000001;
    UUT.dut.mem[2'b01] = 8'b00000000;
    UUT.dut.mem[2'b10] = 8'b01000000;

    // state 0
    UUT.in_valid = 1'b0;
    UUT.select_write = 1'b0;
    UUT.rst_n = 1'b0;
    UUT.out_ready = 1'b1;
    UUT.in_data = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b1;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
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
      UUT.in_valid <= 1'b1;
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
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00100000;
    end

    // state 8
    if (cycle == 7) begin
      UUT.in_valid <= 1'b0;
      UUT.select_write <= 1'b0;
      UUT.rst_n <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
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
