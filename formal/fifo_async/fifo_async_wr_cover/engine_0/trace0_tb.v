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
  reg [0:0] PI_rd_rst_n;
  reg [0:0] PI_in_valid;
  reg [0:0] PI_out_ready;
  reg [0:0] PI_wr_clk;
  reg [7:0] PI_in_data;
  reg [0:0] PI_wr_rst_n;
  fifo_async_wr_cover_formal UUT (
    .rd_rst_n(PI_rd_rst_n),
    .in_valid(PI_in_valid),
    .out_ready(PI_out_ready),
    .wr_clk(PI_wr_clk),
    .in_data(PI_in_data),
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
    // UUT.$auto$async2sync.\cc:110:execute$124  = 1'b1;
    UUT.dut.empty = 1'b0;
    UUT.dut.full = 1'b0;
    UUT.dut.rd_ptr_bin = 3'b000;
    UUT.dut.rd_ptr_gray = 3'b000;
    UUT.dut.rd_ptr_gray_sync1 = 3'b000;
    UUT.dut.rd_ptr_gray_sync2 = 3'b000;
    UUT.dut.wr_ptr_bin = 3'b000;
    UUT.dut.wr_ptr_gray = 3'b000;
    UUT.dut.wr_ptr_gray_sync1 = 3'b000;
    UUT.dut.wr_ptr_gray_sync2 = 3'b000;
    UUT.past_valid = 1'b0;
    UUT.saw_reset = 1'b0;
    UUT.saw_write = 1'b0;
    UUT.dut.mem[2'b00] = 8'b00000000;
    UUT.dut.mem[2'b01] = 8'b00000000;

    // state 0
    PI_rd_rst_n = 1'b1;
    PI_in_valid = 1'b1;
    PI_out_ready = 1'b1;
    PI_wr_clk = 1'b0;
    PI_in_data = 8'b00000000;
    PI_wr_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b1;
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b01000000;
      PI_wr_rst_n <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_wr_rst_n <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_wr_rst_n <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b1;
      PI_out_ready <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b11111111;
      PI_wr_rst_n <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_wr_rst_n <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_rd_rst_n <= 1'b0;
      PI_in_valid <= 1'b0;
      PI_out_ready <= 1'b0;
      PI_wr_clk <= 1'b0;
      PI_in_data <= 8'b00000000;
      PI_wr_rst_n <= 1'b0;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
