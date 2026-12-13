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
  reg [0:0] PI_out_ready;
  reg [7:0] PI_in_data;
  reg [0:0] PI_in_valid;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_wr_clk;
  reg [0:0] PI_wr_rst_n;
  fifo_async_cdc_data_diag_formal UUT (
    .rd_clk(PI_rd_clk),
    .out_ready(PI_out_ready),
    .in_data(PI_in_data),
    .in_valid(PI_in_valid),
    .rd_rst_n(PI_rd_rst_n),
    .wr_clk(PI_wr_clk),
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
    // UUT.$auto$clk2fflogic.\cc:180:execute$reference_mem#0#past_clk#/wr_clk$251  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:196:execute$reference_mem#0#en_q$255  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:199:execute$reference_mem#0#addr_q$257  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:202:execute$reference_mem#0#data_q$259  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$263  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_reads[5:0]#sampled$351  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/accepted_writes[5:0]#sampled$341  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_reset_seen[0:0]#sampled$331  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_reset_seen[0:0]#sampled$321  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_async_cdc_data_diag_formal .\sv:522$77_Y#sampled$275  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_reads#sampled$349  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/accepted_writes#sampled$339  = 6'b000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_reset_seen#sampled$329  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_reset_seen#sampled$319  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$269  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$359  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$363  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$365  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$367  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$395  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$463  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$433  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$453  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$443  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$383  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$373  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$423  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$413  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$403  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$393  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$461  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$431  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$451  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$441  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$381  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$371  = 3'b101;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$421  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$411  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$401  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$391  = 3'b001;
    UUT.dut.mem[2'b00] = 8'b00000001;
    UUT.dut.mem[2'b01] = 8'b01000000;
    UUT.reference_mem[2'b00] = 8'b00001000;
    UUT.reference_mem[2'b01] = 8'b01000000;

    // state 0
    PI_rd_clk = 1'b0;
    PI_out_ready = 1'b0;
    PI_in_data = 8'b00000000;
    PI_in_valid = 1'b0;
    PI_rd_rst_n = 1'b0;
    PI_wr_clk = 1'b0;
    PI_wr_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_in_valid <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b1;
      PI_in_data <= 8'b01010000;
      PI_in_valid <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_wr_rst_n <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_in_valid <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_wr_rst_n <= 1'b1;
    end

    genclock <= cycle < 10;
    cycle <= cycle + 1;
  end
endmodule
