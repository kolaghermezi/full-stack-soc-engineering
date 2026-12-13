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
  skid_buffer_formal UUT (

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
    UUT._witness_.anyinit_procdff_214 = 1'b0;
    UUT._witness_.anyinit_procdff_215 = 1'b0;
    UUT._witness_.anyinit_procdff_216 = 8'b00000000;
    UUT._witness_.anyinit_procdff_217 = 1'b0;
    UUT._witness_.anyinit_procdff_218 = 1'b0;
    UUT._witness_.anyinit_procdff_219 = 8'b01000000;
    UUT.dut.head_data = 8'b00000000;
    UUT.dut.occupancy = 2'b11;
    UUT.dut.skid_data = 8'b00000100;
    UUT.model_count = 2'b10;
    UUT.model_head = 8'b00000000;
    UUT.model_tail = 8'b00010000;
    UUT.past_valid = 1'b1;

    // state 0
    UUT.rst_n = 1'b1;
    UUT.in_valid = 1'b0;
    UUT.in_data = 8'b00010000;
    UUT.out_ready = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.out_ready <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000001;
      UUT.out_ready <= 1'b0;
    end

    // state 3
    if (cycle == 2) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b01000000;
      UUT.out_ready <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10000000;
      UUT.out_ready <= 1'b0;
    end

    // state 5
    if (cycle == 4) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000001;
      UUT.out_ready <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10100011;
      UUT.out_ready <= 1'b0;
    end

    // state 7
    if (cycle == 6) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00100000;
      UUT.out_ready <= 1'b0;
    end

    // state 8
    if (cycle == 7) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10000000;
      UUT.out_ready <= 1'b0;
    end

    // state 9
    if (cycle == 8) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001000;
      UUT.out_ready <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001011;
      UUT.out_ready <= 1'b0;
    end

    // state 11
    if (cycle == 10) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001011;
      UUT.out_ready <= 1'b0;
    end

    // state 12
    if (cycle == 11) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001000;
      UUT.out_ready <= 1'b0;
    end

    // state 13
    if (cycle == 12) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001000;
      UUT.out_ready <= 1'b0;
    end

    // state 14
    if (cycle == 13) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 15
    if (cycle == 14) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 16
    if (cycle == 15) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11001000;
      UUT.out_ready <= 1'b0;
    end

    // state 17
    if (cycle == 16) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11001000;
      UUT.out_ready <= 1'b0;
    end

    // state 18
    if (cycle == 17) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 19
    if (cycle == 18) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 20
    if (cycle == 19) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 21
    if (cycle == 20) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 22
    if (cycle == 21) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11011000;
      UUT.out_ready <= 1'b0;
    end

    // state 23
    if (cycle == 22) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001001;
      UUT.out_ready <= 1'b0;
    end

    // state 24
    if (cycle == 23) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001001;
      UUT.out_ready <= 1'b0;
    end

    // state 25
    if (cycle == 24) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10101010;
      UUT.out_ready <= 1'b0;
    end

    // state 26
    if (cycle == 25) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.out_ready <= 1'b0;
    end

    // state 27
    if (cycle == 26) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001010;
      UUT.out_ready <= 1'b0;
    end

    // state 28
    if (cycle == 27) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001011;
      UUT.out_ready <= 1'b0;
    end

    // state 29
    if (cycle == 28) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001011;
      UUT.out_ready <= 1'b0;
    end

    // state 30
    if (cycle == 29) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001011;
      UUT.out_ready <= 1'b0;
    end

    // state 31
    if (cycle == 30) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10011000;
      UUT.out_ready <= 1'b0;
    end

    // state 32
    if (cycle == 31) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b10001001;
      UUT.out_ready <= 1'b0;
    end

    // state 33
    if (cycle == 32) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11001000;
      UUT.out_ready <= 1'b0;
    end

    // state 34
    if (cycle == 33) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11001000;
      UUT.out_ready <= 1'b0;
    end

    // state 35
    if (cycle == 34) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11001000;
      UUT.out_ready <= 1'b0;
    end

    // state 36
    if (cycle == 35) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11001000;
      UUT.out_ready <= 1'b0;
    end

    // state 37
    if (cycle == 36) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000010;
      UUT.out_ready <= 1'b0;
    end

    // state 38
    if (cycle == 37) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000010;
      UUT.out_ready <= 1'b0;
    end

    // state 39
    if (cycle == 38) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b11111110;
      UUT.out_ready <= 1'b1;
    end

    // state 40
    if (cycle == 39) begin
      UUT.rst_n <= 1'b1;
      UUT.in_valid <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.out_ready <= 1'b0;
    end

    genclock <= cycle < 40;
    cycle <= cycle + 1;
  end
endmodule
