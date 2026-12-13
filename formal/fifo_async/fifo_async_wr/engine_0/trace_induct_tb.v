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
  reg [0:0] PI_rd_clk;
  reg [0:0] PI_wr_clk;
  reg [0:0] PI_in_valid;
  reg [7:0] PI_in_data;
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_out_ready;
  fifo_async_wr_formal UUT (
    .wr_rst_n(PI_wr_rst_n),
    .rd_clk(PI_rd_clk),
    .wr_clk(PI_wr_clk),
    .in_valid(PI_in_valid),
    .in_data(PI_in_data),
    .rd_rst_n(PI_rd_rst_n),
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
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$235  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:81:sample_control_edge$/wr_clk#sampled$249  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0$past$fifo_async_wr_formal .\sv:285$9$0[0:0]$70#sampled$261  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0$past$fifo_async_wr_formal .\sv:285$9$0[0:0]$70#sampled$519  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_wr_formal .\sv:180$24_EN#sampled$367  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_wr_formal .\sv:208$38_EN#sampled$353  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_wr_formal .\sv:218$41_EN#sampled$325  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_wr_formal .\sv:257$52_EN#sampled$311  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_async_wr_formal .\sv:287$72_EN#sampled$297  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assume$fifo_async_wr_formal .\sv:150$12_EN#sampled$255  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assume$fifo_async_wr_formal .\sv:163$16_EN#sampled$241  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:180$26_Y#sampled$415  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:182$29_Y#sampled$401  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:188$36_Y#sampled$373  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:210$40_Y#sampled$359  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:220$42_Y#sampled$345  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:226$44_Y#sampled$331  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:259$68_Y#sampled$317  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:287$73_Y#sampled$303  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:289$75_Y#sampled$289  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$eq$fifo_async_wr_formal .\sv:291$77_Y#sampled$275  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_not$fifo_async_wr_formal .\sv:163$17_Y#sampled$247  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_not$fifo_async_wr_formal .\sv:184$32_Y#sampled$387  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:204$1$0#sampled$477  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:206$2$0#sampled$467  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:212$3$0#sampled$457  = 3'b001;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:220$4$0#sampled$447  = 3'b100;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:226$5$0#sampled$437  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:251$6$0#sampled$507  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:253$7$0#sampled$497  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:263$8$0#sampled$487  = 3'b001;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_async_wr_formal .\sv:285$9$0#sampled$517  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_wr_ptr_bin#sampled$449  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_wr_ptr_gray#sampled$439  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_write_fire#sampled$469  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rd_past_valid#sampled$427  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_past_valid#sampled$417  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/wr_rst_n#sampled$479  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$419  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/wr_clk$527  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$531  = 8'b00010000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$533  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$535  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:81:sample_control_edge$/rd_clk#sampled$563  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/empty[0:0]#sampled$631  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/full[0:0]#sampled$601  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_bin[2:0]#sampled$621  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray[2:0]#sampled$611  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync1[2:0]#sampled$551  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr_gray_sync2[2:0]#sampled$541  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_bin[2:0]#sampled$591  = 3'b110;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray[2:0]#sampled$581  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync1[2:0]#sampled$571  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr_gray_sync2[2:0]#sampled$561  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/empty#sampled$629  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$599  = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_bin#sampled$619  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray#sampled$609  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync1#sampled$549  = 3'b010;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr_gray_sync2#sampled$539  = 3'b111;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_bin#sampled$589  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray#sampled$579  = 3'b001;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync1#sampled$569  = 3'b100;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr_gray_sync2#sampled$559  = 3'b000;
    UUT.dut.mem[2'b10] = 8'b01100010;
    UUT.dut.mem[2'b11] = 8'b00000001;
    UUT.dut.mem[2'b00] = 8'b00000000;
    UUT.dut.mem[2'b01] = 8'b00000100;

    // state 0
    PI_wr_rst_n = 1'b0;
    PI_rd_clk = 1'b0;
    PI_wr_clk = 1'b1;
    PI_in_valid = 1'b1;
    PI_in_data = 8'b00000000;
    PI_rd_rst_n = 1'b0;
    PI_out_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000010;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b10000100;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00001000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 8
    if (cycle == 7) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 10
    if (cycle == 9) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b01000001;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b10100000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 12
    if (cycle == 11) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b01010000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b0;
    end

    // state 13
    if (cycle == 12) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 14
    if (cycle == 13) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00110000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 16
    if (cycle == 15) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 17
    if (cycle == 16) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 18
    if (cycle == 17) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 19
    if (cycle == 18) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 20
    if (cycle == 19) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 21
    if (cycle == 20) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 22
    if (cycle == 21) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000001;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 23
    if (cycle == 22) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 24
    if (cycle == 23) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b1;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00001000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b1;
    end

    // state 25
    if (cycle == 24) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b00000100;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b1;
    end

    // state 26
    if (cycle == 25) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00010000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 27
    if (cycle == 26) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b1;
      PI_out_ready <= 1'b0;
    end

    // state 28
    if (cycle == 27) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_in_data <= 8'b10000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 29
    if (cycle == 28) begin
      PI_wr_rst_n <= 1'b1;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000101;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    // state 30
    if (cycle == 29) begin
      PI_wr_rst_n <= 1'b0;
      PI_rd_clk <= 1'b0;
      PI_wr_clk <= 1'b1;
      PI_in_valid <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_rd_rst_n <= 1'b0;
      PI_out_ready <= 1'b0;
    end

    genclock <= cycle < 30;
    cycle <= cycle + 1;
  end
endmodule
