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
  wire [0:0] PI_clk = clock;
  reg [3:0] PI_req;
  reg [0:0] PI_advance;
  rr_arbiter_cover UUT (
    .rst_n(PI_rst_n),
    .clk(PI_clk),
    .req(PI_req),
    .advance(PI_advance)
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
    // UUT.$auto$async2sync.\cc:101:execute$137  = 1'b0;
    // UUT.$auto$async2sync.\cc:110:execute$141  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$147  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$153  = 1'b1;
    // UUT.$auto$async2sync.\cc:110:execute$159  = 1'b1;
    UUT.dut.priority_ptr = 2'b01;
    UUT.f_past_valid = 1'b0;
    UUT.rotation_complete = 1'b0;
    UUT.rotation_count = 3'b000;

    // state 0
    PI_rst_n = 1'b0;
    PI_req = 4'b0011;
    PI_advance = 1'b1;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      PI_rst_n <= 1'b1;
      PI_req <= 4'b1111;
      PI_advance <= 1'b1;
    end

    // state 2
    if (cycle == 1) begin
      PI_rst_n <= 1'b1;
      PI_req <= 4'b1111;
      PI_advance <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      PI_rst_n <= 1'b1;
      PI_req <= 4'b1111;
      PI_advance <= 1'b1;
    end

    // state 4
    if (cycle == 3) begin
      PI_rst_n <= 1'b1;
      PI_req <= 4'b1111;
      PI_advance <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      PI_rst_n <= 1'b1;
      PI_req <= 4'b1111;
      PI_advance <= 1'b1;
    end

    // state 6
    if (cycle == 5) begin
      PI_rst_n <= 1'b1;
      PI_req <= 4'b1000;
      PI_advance <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      PI_rst_n <= 1'b0;
      PI_req <= 4'b0000;
      PI_advance <= 1'b0;
    end

    genclock <= cycle < 7;
    cycle <= cycle + 1;
  end
endmodule
