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
  fifo_sync_equiv_miter UUT (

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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/clk#sampled$294  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/reset_sampled[0:0]#sampled$398  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/saw_read[0:0]#sampled$428  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/saw_simultaneous[0:0]#sampled$418  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/saw_write[0:0]#sampled$438  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_equiv_miter .\sv:67$12_EN#sampled$332  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assume$fifo_sync_equiv_miter .\sv:61$9_EN#sampled$300  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_equiv_miter .\sv:67$13_Y#sampled$394  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_equiv_miter .\sv:68$15_Y#sampled$380  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_equiv_miter .\sv:69$17_Y#sampled$366  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_equiv_miter .\sv:70$19_Y#sampled$352  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_equiv_miter .\sv:71$21_Y#sampled$338  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_sync_equiv_miter .\sv:74$23_Y#sampled$324  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_not$fifo_sync_equiv_miter .\sv:55$38_Y#sampled$306  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/first_edge#sampled$406  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/reset_sampled#sampled$396  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/saw_read#sampled$426  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/saw_simultaneous#sampled$416  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/saw_write#sampled$436  = 1'b0;
    UUT.clk = 1'b1;
    // UUT.instrumented.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$446  = 1'b0;
    // UUT.instrumented.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$450  = 8'b10100101;
    // UUT.instrumented.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$452  = 2'b10;
    // UUT.instrumented.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$454  = 8'b00100000;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$480  = 3'b010;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$490  = 8'b00000010;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[1:0]#sampled$460  = 2'b11;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[1:0]#sampled$470  = 2'b10;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$478  = 3'b000;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$488  = 8'b00000000;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$458  = 2'b00;
    // UUT.instrumented.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$468  = 2'b00;
    // UUT.production.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$498  = 1'b1;
    // UUT.production.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$502  = 8'b10000000;
    // UUT.production.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$504  = 2'b10;
    // UUT.production.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$506  = 8'b00000000;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$532  = 3'b000;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$542  = 8'b00000000;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[1:0]#sampled$512  = 2'b10;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[1:0]#sampled$522  = 2'b00;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$530  = 3'b010;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$540  = 8'b00000010;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$510  = 2'b00;
    // UUT.production.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$520  = 2'b01;
    UUT.instrumented.mem[2'b11] = 8'b00000000;
    UUT.instrumented.mem[2'b00] = 8'b00001000;
    UUT.instrumented.mem[2'b01] = 8'b00010000;
    UUT.instrumented.mem[2'b10] = 8'b01000000;
    UUT.production.mem[2'b00] = 8'b00000000;
    UUT.production.mem[2'b01] = 8'b00001000;
    UUT.production.mem[2'b10] = 8'b11111000;
    UUT.production.mem[2'b11] = 8'b01000000;

    // state 0
    UUT.rst_n = 1'b0;
    UUT.proof_addr = 2'b00;
    UUT.out_ready = 1'b0;
    UUT.in_valid = 1'b1;
    UUT.in_data = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 2
    if (cycle == 1) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b01000000;
    end

    // state 3
    if (cycle == 2) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b01000000;
    end

    // state 4
    if (cycle == 3) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10000000;
    end

    // state 5
    if (cycle == 4) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b10;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00010000;
    end

    // state 6
    if (cycle == 5) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    // state 7
    if (cycle == 6) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b10;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b01000000;
    end

    // state 8
    if (cycle == 7) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 9
    if (cycle == 8) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b01000101;
    end

    // state 10
    if (cycle == 9) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000001;
    end

    // state 11
    if (cycle == 10) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b01000000;
    end

    // state 12
    if (cycle == 11) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
    end

    // state 13
    if (cycle == 12) begin
      UUT.rst_n <= 1'b1;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b01000101;
    end

    // state 14
    if (cycle == 13) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b10000000;
    end

    // state 15
    if (cycle == 14) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b00;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b01000000;
    end

    // state 16
    if (cycle == 15) begin
      UUT.rst_n <= 1'b0;
      UUT.proof_addr <= 2'b01;
      UUT.out_ready <= 1'b0;
      UUT.in_valid <= 1'b1;
      UUT.in_data <= 8'b00000000;
    end

    genclock <= cycle < 16;
    cycle <= cycle + 1;
  end
endmodule
