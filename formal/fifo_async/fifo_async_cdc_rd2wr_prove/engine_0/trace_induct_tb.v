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
  reg [0:0] PI_wr_clk;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_in_valid;
  reg [7:0] PI_in_data;
  reg [0:0] PI_rd_clk;
  reg [0:0] PI_out_ready;
  fifo_async_cdc_rd2wr_formal UUT (
    .wr_rst_n(PI_wr_rst_n),
    .wr_clk(PI_wr_clk),
    .rd_rst_n(PI_rd_rst_n),
    .in_valid(PI_in_valid),
    .in_data(PI_in_data),
    .rd_clk(PI_rd_clk),
    .out_ready(PI_out_ready)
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$143  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_cdc_rd2wr_formal .\sv:142$11_EN#sampled$191  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_cdc_rd2wr_formal .\sv:148$13_EN#sampled$177  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_cdc_rd2wr_formal .\sv:162$16_EN#sampled$163  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_cdc_rd2wr_formal .\sv:169$18_EN#sampled$149  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_cdc_rd2wr_formal .\sv:142$12_Y#sampled$197  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_cdc_rd2wr_formal .\sv:149$14_Y#sampled$183  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_cdc_rd2wr_formal .\sv:162$17_Y#sampled$169  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_cdc_rd2wr_formal .\sv:170$19_Y#sampled$155  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_cdc_rd2wr_formal .\sv:138$1$0#sampled$229  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_cdc_rd2wr_formal .\sv:150$2$0#sampled$219  = 3'b011;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_cdc_rd2wr_formal .\sv:159$3$0#sampled$209  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_cdc_rd2wr_formal .\sv:171$4$0#sampled$199  = 3'b110;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_rd_ptr_gray#sampled$221  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_rd_ptr_gray_sync1#sampled$201  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_rst_n#sampled$211  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_sample_valid#sampled$239  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$241  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$249  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$253  = 8'b01000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$255  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$257  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$285  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$353  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$323  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$343  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$333  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$273  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$263  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$313  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$303  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$293  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$283  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$351  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$321  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$341  = 3'b011;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$331  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$271  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$261  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$311  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$301  = 3'b011;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$291  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$281  = 3'b000;
    UUT.dut.mem[2'b11] = 8'b00000000;
    UUT.dut.mem[2'b00] = 8'b11111111;

    // state 0
    PI_wr_rst_n = 1'b1;
    PI_wr_clk = 1'b1;
    PI_rd_rst_n = 1'b0;
    PI_in_valid = 1'b0;
    PI_in_data = 8'b00000000;
    PI_rd_clk = 1'b1;
    PI_out_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wr_rst_n <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_wr_rst_n <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b01000000;
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_wr_rst_n <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_wr_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_wr_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000001;
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_wr_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      PI_wr_rst_n <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000001;
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b0;
    end

    // state 8
    if (cycle == 7) begin
      PI_wr_rst_n <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      PI_wr_rst_n <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000001;
      PI_rd_clk <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_wr_rst_n <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_clk <= 1'b1;
      PI_out_ready <= 1'b0;
    end

    genclock <= cycle < 10;
    cycle <= cycle + 1;
  end
endmodule
