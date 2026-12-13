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
  reg [0:0] PI_in_valid;
  reg [0:0] PI_out_ready;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_rd_clk;
  reg [0:0] PI_wr_rst_n;
  fifo_async_cdc_wrap_formal UUT (
    .wr_clk(PI_wr_clk),
    .in_data(PI_in_data),
    .in_valid(PI_in_valid),
    .out_ready(PI_out_ready),
    .rd_rst_n(PI_rd_rst_n),
    .rd_clk(PI_rd_clk),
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$245  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$319  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_reads[5:0]#sampled$367  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_writes[5:0]#sampled$357  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/captured_data[7:0]#sampled$347  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_reset_seen[0:0]#sampled$327  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/selected_write_seen[0:0]#sampled$337  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_reset_seen[0:0]#sampled$317  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_async_cdc_wrap_formal .\sv:571$76_Y#sampled$257  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_reads#sampled$365  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_writes#sampled$355  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/captured_data#sampled$345  = 8'b00000100;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_reset_seen#sampled$325  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/selected_write_seen#sampled$335  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_reset_seen#sampled$315  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$251  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$375  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$379  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$381  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$383  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$411  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$479  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$449  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$469  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$459  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$399  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$389  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$439  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$429  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$419  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$409  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$477  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$447  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$467  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$457  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$397  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$387  = 3'b111;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$437  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$427  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$417  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$407  = 3'b000;
    UUT.selected_index = 6'b001000;
    UUT.dut.mem[2'b01] = 8'b00010000;
    UUT.dut.mem[2'b00] = 8'b00110001;
    UUT.dut.mem[2'b10] = 8'b10000010;
    UUT.dut.mem[2'b11] = 8'b01000100;

    // state 0
    PI_wr_clk = 1'b0;
    PI_in_data = 8'b00000000;
    PI_in_valid = 1'b0;
    PI_out_ready = 1'b0;
    PI_rd_rst_n = 1'b0;
    PI_rd_clk = 1'b0;
    PI_wr_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00101010;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00011001;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b10000010;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00010010;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b10000010;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b01000100;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b10000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 12
    if (cycle == 11) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 13
    if (cycle == 12) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 14
    if (cycle == 13) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 16
    if (cycle == 15) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00010010;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 17
    if (cycle == 16) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 18
    if (cycle == 17) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00010000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 19
    if (cycle == 18) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 20
    if (cycle == 19) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00010000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 21
    if (cycle == 20) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 22
    if (cycle == 21) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 23
    if (cycle == 22) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 24
    if (cycle == 23) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b11000100;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 25
    if (cycle == 24) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 26
    if (cycle == 25) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 27
    if (cycle == 26) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 28
    if (cycle == 27) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 29
    if (cycle == 28) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 30
    if (cycle == 29) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00101000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 31
    if (cycle == 30) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 32
    if (cycle == 31) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 33
    if (cycle == 32) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 34
    if (cycle == 33) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 35
    if (cycle == 34) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00010000;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 36
    if (cycle == 35) begin
      PI_wr_clk <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 37
    if (cycle == 36) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 38
    if (cycle == 37) begin
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    genclock <= cycle < 38;
    cycle <= cycle + 1;
  end
endmodule
