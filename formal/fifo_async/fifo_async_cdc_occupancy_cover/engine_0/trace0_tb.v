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
  reg [0:0] PI_rd_clk;
  reg [0:0] PI_in_valid;
  reg [7:0] PI_in_data;
  reg [0:0] PI_out_ready;
  reg [0:0] PI_wr_rst_n;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_wr_clk;
  fifo_async_cdc_occupancy_formal UUT (
    .rd_clk(PI_rd_clk),
    .in_valid(PI_in_valid),
    .in_data(PI_in_data),
    .out_ready(PI_out_ready),
    .wr_rst_n(PI_wr_rst_n),
    .rd_rst_n(PI_rd_rst_n),
    .wr_clk(PI_wr_clk)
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$269  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$287  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/full_observed[0:0]#sampled$305  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_edges[7:0]#sampled$335  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_reset_seen[0:0]#sampled$295  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/reads_observed[2:0]#sampled$345  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_edges[7:0]#sampled$315  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_reset_seen[0:0]#sampled$285  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/writes_observed[2:0]#sampled$325  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_async_cdc_occupancy_formal .\sv:525$82_Y#sampled$281  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/full_observed#sampled$303  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_edges#sampled$333  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_reset_seen#sampled$293  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/reads_observed#sampled$343  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_edges#sampled$313  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_reset_seen#sampled$283  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/writes_observed#sampled$323  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$275  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$353  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$357  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$359  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$361  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$389  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$457  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$427  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$447  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$437  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$377  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$367  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$417  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$407  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$397  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$387  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$455  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$425  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$445  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$435  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$375  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$365  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$415  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$405  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$395  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$385  = 3'b100;
    UUT.dut.mem[2'b00] = 8'b01000000;
    UUT.dut.mem[2'b01] = 8'b00000000;
    UUT.dut.mem[2'b10] = 8'b00000000;
    UUT.dut.mem[2'b11] = 8'b10000000;

    // state 0
    PI_rd_clk = 1'b0;
    PI_in_valid = 1'b0;
    PI_in_data = 8'b00000000;
    PI_out_ready = 1'b0;
    PI_wr_rst_n = 1'b0;
    PI_rd_rst_n = 1'b0;
    PI_wr_clk = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b10000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 9
    if (cycle == 8) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 11
    if (cycle == 10) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 12
    if (cycle == 11) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 13
    if (cycle == 12) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 14
    if (cycle == 13) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00100000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 16
    if (cycle == 15) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b1;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 17
    if (cycle == 16) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b10000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    // state 18
    if (cycle == 17) begin
      PI_rd_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00100000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
    end

    // state 19
    if (cycle == 18) begin
      PI_rd_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_out_ready <= 1'b0;
      PI_wr_rst_n <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
    end

    genclock <= cycle < 19;
    cycle <= cycle + 1;
  end
endmodule
