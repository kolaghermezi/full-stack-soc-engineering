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
  reg [0:0] PI_out_ready;
  reg [7:0] PI_in_data;
  reg [0:0] PI_wr_clk;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_in_valid;
  reg [0:0] PI_wr_rst_n;
  fifo_async_wr_transition_formal UUT (
    .out_ready(PI_out_ready),
    .in_data(PI_in_data),
    .wr_clk(PI_wr_clk),
    .rd_rst_n(PI_rd_rst_n),
    .in_valid(PI_in_valid),
    .wr_rst_n(PI_wr_rst_n)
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$118  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/expected_bin[2:0]#sampled$168  = 3'b100;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/expected_gray[2:0]#sampled$158  = 3'b010;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_wr_transition_formal .\sv:189$2_EN#sampled$138  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_transition_formal .\sv:190$3_Y#sampled$144  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_transition_formal .\sv:195$5_Y#sampled$130  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_bin#sampled$166  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_gray#sampled$156  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_valid#sampled$146  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$148  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$176  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$180  = 8'b01000110;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$182  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$184  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$212  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$280  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$250  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$270  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$260  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$200  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$190  = 3'b101;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$240  = 3'b101;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$230  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$220  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$210  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$278  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$248  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$268  = 3'b110;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$258  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$198  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$188  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$238  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$228  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$218  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$208  = 3'b001;
    UUT.dut.mem[2'b10] = 8'b01000101;
    UUT.dut.mem[2'b00] = 8'b00010000;

    // state 0
    PI_out_ready = 1'b1;
    PI_in_data = 8'b00000000;
    PI_wr_clk = 1'b1;
    PI_rd_rst_n = 1'b1;
    PI_in_valid = 1'b0;
    PI_wr_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_wr_rst_n <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b01001101;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_wr_rst_n <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000100;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_wr_rst_n <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000001;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_wr_rst_n <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_wr_rst_n <= 1'b0;
    end

    genclock <= cycle < 5;
    cycle <= cycle + 1;
  end
endmodule
