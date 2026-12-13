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
  reg [0:0] PI_rst_n;
  reg [0:0] PI_s_data;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_s_valid;
  reg [0:0] PI_m_ready;
  register_slice_cover UUT (
    .rst_n(PI_rst_n),
    .s_data(PI_s_data),
    .clk(PI_clk),
    .s_valid(PI_s_valid),
    .m_ready(PI_m_ready)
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
    // UUT.$auto$async2sync.\cc:101:execute$129  = 1'b0;
    // UUT.$auto$async2sync.\cc:110:execute$133  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$139  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$145  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$151  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$157  = 1'b1;
    UUT.dut.data_q = 1'b0;
    UUT.dut.valid_q = 1'b0;
    UUT.initialized = 1'b0;
    UUT.previous_drain = 1'b0;
    UUT.previous_occupied = 1'b0;
    UUT.stall_count = 3'b000;

    // state 0
    PI_rst_n = 1'b0;
    PI_s_data = 1'b0;
    PI_s_valid = 1'b0;
    PI_m_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst_n <= 1'b1;
      PI_s_data <= 1'b1;
      PI_s_valid <= 1'b1;
      PI_m_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      PI_rst_n <= 1'b1;
      PI_s_data <= 1'b0;
      PI_s_valid <= 1'b0;
      PI_m_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      PI_rst_n <= 1'b1;
      PI_s_data <= 1'b0;
      PI_s_valid <= 1'b1;
      PI_m_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      PI_rst_n <= 1'b1;
      PI_s_data <= 1'b0;
      PI_s_valid <= 1'b0;
      PI_m_ready <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      PI_rst_n <= 1'b1;
      PI_s_data <= 1'b0;
      PI_s_valid <= 1'b0;
      PI_m_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      PI_rst_n <= 1'b0;
      PI_s_data <= 1'b0;
      PI_s_valid <= 1'b0;
      PI_m_ready <= 1'b0;
    end

    genclock <= cycle < 6;
    cycle <= cycle + 1;
  end
endmodule
