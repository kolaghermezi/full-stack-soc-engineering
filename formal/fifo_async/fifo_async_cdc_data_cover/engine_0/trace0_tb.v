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
  reg [0:0] PI_wr_rst_n;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_in_valid;
  reg [0:0] PI_rd_clk;
  reg [0:0] PI_wr_clk;
  reg [0:0] PI_out_ready;
  reg [7:0] PI_in_data;
  fifo_async_cdc_data_formal UUT (
    .wr_rst_n(PI_wr_rst_n),
    .rd_rst_n(PI_rd_rst_n),
    .in_valid(PI_in_valid),
    .rd_clk(PI_rd_clk),
    .wr_clk(PI_wr_clk),
    .out_ready(PI_out_ready),
    .in_data(PI_in_data)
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$272  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$332  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_reads[5:0]#sampled$360  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_writes[5:0]#sampled$350  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/full_observed[0:0]#sampled$380  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_edges[7:0]#sampled$390  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_reset_seen[0:0]#sampled$340  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_edges[7:0]#sampled$370  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_reset_seen[0:0]#sampled$330  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_async_cdc_data_formal .\sv:512$86_Y#sampled$284  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_reads#sampled$358  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_writes#sampled$348  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/full_observed#sampled$378  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_edges#sampled$388  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_reset_seen#sampled$338  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_edges#sampled$368  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_reset_seen#sampled$328  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$278  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$398  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$402  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$404  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$406  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$434  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$502  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$472  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$492  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$482  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$422  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$412  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$462  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$452  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$442  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$432  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$500  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$470  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$490  = 3'b101;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$480  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$420  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$410  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$460  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$450  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$440  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$430  = 3'b000;
    UUT.dut.mem[2'b01] = 8'b00010000;
    UUT.dut.mem[2'b00] = 8'b00010000;
    UUT.dut.mem[2'b10] = 8'b00000000;
    UUT.dut.mem[2'b11] = 8'b00010101;

    // state 0
    PI_wr_rst_n = 1'b0;
    PI_rd_rst_n = 1'b0;
    PI_in_valid = 1'b0;
    PI_rd_clk = 1'b0;
    PI_wr_clk = 1'b0;
    PI_out_ready = 1'b0;
    PI_in_data = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b10000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
    end

    // state 3
    if (cycle == 2) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00010100;
    end

    // state 4
    if (cycle == 3) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000001;
    end

    // state 5
    if (cycle == 4) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00001000;
    end

    // state 6
    if (cycle == 5) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
    end

    // state 7
    if (cycle == 6) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
    end

    // state 8
    if (cycle == 7) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00010101;
    end

    // state 9
    if (cycle == 8) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b10000000;
    end

    // state 10
    if (cycle == 9) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000010;
    end

    // state 11
    if (cycle == 10) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000010;
    end

    // state 12
    if (cycle == 11) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000000;
    end

    // state 13
    if (cycle == 12) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
    end

    // state 14
    if (cycle == 13) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000000;
    end

    // state 15
    if (cycle == 14) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00010001;
    end

    // state 16
    if (cycle == 15) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000000;
    end

    // state 17
    if (cycle == 16) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
    end

    // state 18
    if (cycle == 17) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000001;
    end

    // state 19
    if (cycle == 18) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
    end

    genclock <= cycle < 19;
    cycle <= cycle + 1;
  end
endmodule
