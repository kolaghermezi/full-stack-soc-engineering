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
  reg [7:0] PI_in_data;
  wire [0:0] PI_clk = clock;
  fifo_async_rd_cover_formal UUT (
    .in_data(PI_in_data),
    .clk(PI_clk)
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
    // UUT.$auto$async2sync.\cc:110:execute$138  = 1'b1;
    UUT.dut.empty = 1'b1;
    UUT.dut.full = 1'b0;
    UUT.dut.rd_ptr_bin = 3'b000;
    UUT.dut.rd_ptr_gray = 3'b000;
    UUT.dut.rd_ptr_gray_sync1 = 3'b000;
    UUT.dut.rd_ptr_gray_sync2 = 3'b000;
    UUT.dut.wr_ptr_bin = 3'b100;
    UUT.dut.wr_ptr_gray = 3'b110;
    UUT.dut.wr_ptr_gray_sync1 = 3'b110;
    UUT.dut.wr_ptr_gray_sync2 = 3'b110;
    UUT.initialized = 1'b0;
    UUT.reads_seen = 3'b000;
    UUT.writes_seen = 3'b000;
    UUT.dut.mem[2'b00] = 8'b00000000;
    UUT.dut.mem[2'b01] = 8'b00000000;
    UUT.dut.mem[2'b10] = 8'b00000000;
    UUT.dut.mem[2'b11] = 8'b00000000;

    // state 0
    PI_in_data = 8'b00000000;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_in_data <= 8'b00000000;
    end

    // state 2
    if (cycle == 1) begin
      PI_in_data <= 8'b00000000;
    end

    // state 3
    if (cycle == 2) begin
      PI_in_data <= 8'b00000000;
    end

    // state 4
    if (cycle == 3) begin
      PI_in_data <= 8'b00000000;
    end

    // state 5
    if (cycle == 4) begin
      PI_in_data <= 8'b00000000;
    end

    // state 6
    if (cycle == 5) begin
      PI_in_data <= 8'b00000000;
    end

    // state 7
    if (cycle == 6) begin
      PI_in_data <= 8'b00000000;
    end

    // state 8
    if (cycle == 7) begin
      PI_in_data <= 8'b00000000;
    end

    // state 9
    if (cycle == 8) begin
      PI_in_data <= 8'b00000000;
    end

    // state 10
    if (cycle == 9) begin
      PI_in_data <= 8'b00000000;
    end

    genclock <= cycle < 10;
    cycle <= cycle + 1;
  end
endmodule
