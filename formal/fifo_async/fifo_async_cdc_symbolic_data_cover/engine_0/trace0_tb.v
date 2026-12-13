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
  reg [0:0] PI_wr_clk;
  reg [7:0] PI_in_data;
  reg [0:0] PI_out_ready;
  reg [0:0] PI_wr_rst_n;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_rd_clk;
  reg [0:0] PI_in_valid;
  fifo_async_cdc_symbolic_data_formal UUT (
    .wr_clk(PI_wr_clk),
    .in_data(PI_in_data),
    .out_ready(PI_out_ready),
    .wr_rst_n(PI_wr_rst_n),
    .rd_rst_n(PI_rd_rst_n),
    .rd_clk(PI_rd_clk),
    .in_valid(PI_in_valid)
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$236  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$310  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_reads[5:0]#sampled$358  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_writes[5:0]#sampled$348  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/captured_data[7:0]#sampled$338  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_reset_seen[0:0]#sampled$318  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/selected_write_seen[0:0]#sampled$328  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_reset_seen[0:0]#sampled$308  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_async_cdc_symbolic_data_formal .\sv:493$67_Y#sampled$248  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_reads#sampled$356  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_writes#sampled$346  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/captured_data#sampled$336  = 8'b10000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_reset_seen#sampled$316  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/selected_write_seen#sampled$326  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_reset_seen#sampled$306  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$242  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$366  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$370  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$372  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$374  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$402  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$470  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$440  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$460  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$450  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$390  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$380  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$430  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$420  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$410  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$400  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$468  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$438  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$458  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$448  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$388  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$378  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$428  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$418  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$408  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$398  = 3'b000;
    UUT.selected_index = 6'b000000;
    UUT.dut.mem[2'b00] = 8'b00000000;
    UUT.dut.mem[2'b01] = 8'b00000000;

    // state 0
    PI_wr_clk = 1'b0;
    PI_in_data = 8'b00000000;
    PI_out_ready = 1'b0;
    PI_wr_rst_n = 1'b0;
    PI_rd_rst_n = 1'b0;
    PI_rd_clk = 1'b0;
    PI_in_valid = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b10000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00001000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
    end

    genclock <= cycle < 10;
    cycle <= cycle + 1;
  end
endmodule
