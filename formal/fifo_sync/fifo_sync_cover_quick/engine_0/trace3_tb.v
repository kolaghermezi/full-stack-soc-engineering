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
  fifo_sync_formal UUT (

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
    // UUT.$auto$clk2fflogic.\cc:180:execute$ghost_mem#0#past_clk#/clk$727  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:196:execute$ghost_mem#0#en_q$731  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:196:execute$ghost_mem#4#en_q$779  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:196:execute$ghost_mem#5#en_q$791  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:196:execute$ghost_mem#9#en_q$839  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:199:execute$ghost_mem#12#addr_q$877  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:199:execute$ghost_mem#3#addr_q$769  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:199:execute$ghost_mem#4#addr_q$781  = 2'b00;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#10#data_q$855  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#11#data_q$867  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#12#data_q$879  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#4#data_q$783  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#5#data_q$795  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#6#data_q$807  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#7#data_q$819  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:202:execute$ghost_mem#9#data_q$843  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/expected_read_data[7:0]#sampled$1173  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_read_count[2:0]#sampled$1283  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/formal_write_count[2:0]#sampled$1293  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/ghost_count[2:0]#sampled$1193  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$0/read_pending[0:0]#sampled$1183  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$assert$fifo_sync_formal .\sv:331$118_EN#sampled$889  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal .\sv:575$189_Y#sampled$923  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal .\sv:579$194_Y#sampled$909  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$logic_and$fifo_sync_formal .\sv:586$198_Y#sampled$895  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:397$4$0#sampled$1271  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:421$5$0#sampled$1261  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:421$6$0#sampled$1251  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:427$7$0#sampled$1241  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:437$8$0#sampled$1231  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:447$9$0#sampled$1221  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$$past$fifo_sync_formal .\sv:456$10$0#sampled$1211  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/expected_read_data#sampled$1171  = 8'b00000000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/f_past_valid#sampled$1201  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_read_count#sampled$1281  = 3'b100;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/formal_write_count#sampled$1291  = 3'b101;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/full#sampled$937  = 1'b1;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/ghost_count#sampled$1191  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$1213  = 3'b000;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/read_fire#sampled$1263  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/read_pending#sampled$1181  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/rst_n#sampled$1273  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$/write_fire#sampled$1253  = 1'b0;
    // UUT.$auto$clk2fflogic.\cc:95:sample_data$1'1#sampled$1203  = 1'b0;
    UUT.clk = 1'b0;
    // UUT.dut.$auto$clk2fflogic.\cc:180:execute$mem#0#past_clk#/clk$1301  = 1'b1;
    // UUT.dut.$auto$clk2fflogic.\cc:196:execute$mem#0#en_q$1305  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:199:execute$mem#0#addr_q$1307  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:202:execute$mem#0#data_q$1309  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/occupancy[2:0]#sampled$1335  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/out_data[7:0]#sampled$1345  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/rd_ptr[1:0]#sampled$1315  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$$0/wr_ptr[1:0]#sampled$1325  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/occupancy#sampled$1333  = 3'b000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/out_data#sampled$1343  = 8'b00000000;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/rd_ptr#sampled$1313  = 2'b00;
    // UUT.dut.$auto$clk2fflogic.\cc:95:sample_data$/wr_ptr#sampled$1323  = 2'b10;
    UUT.dut.mem[2'b00] = 8'b00000000;
    UUT.dut.mem[2'b01] = 8'b11111011;
    UUT.dut.mem[2'b10] = 8'b11111111;
    UUT.dut.mem[2'b11] = 8'b00000000;
    UUT.ghost_mem[2'b11] = 8'b00000000;
    UUT.ghost_mem[2'b10] = 8'b00000000;
    UUT.ghost_mem[2'b01] = 8'b00000000;
    UUT.ghost_mem[2'b00] = 8'b00001000;

    // state 0
    UUT.in_valid = 1'b1;
    UUT.out_ready = 1'b0;
    UUT.in_data = 8'b00000000;
    UUT.rst_n = 1'b0;
  end
  always @(posedge clock) begin
    // state 1
    if (cycle == 0) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
    end

    // state 2
    if (cycle == 1) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000100;
      UUT.rst_n <= 1'b1;
    end

    // state 3
    if (cycle == 2) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
    end

    // state 4
    if (cycle == 3) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b11111011;
      UUT.rst_n <= 1'b1;
    end

    // state 5
    if (cycle == 4) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
    end

    // state 6
    if (cycle == 5) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b11111111;
      UUT.rst_n <= 1'b1;
    end

    // state 7
    if (cycle == 6) begin
      UUT.in_valid <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
    end

    // state 8
    if (cycle == 7) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
    end

    // state 9
    if (cycle == 8) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000100;
      UUT.rst_n <= 1'b0;
    end

    // state 10
    if (cycle == 9) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b11111111;
      UUT.rst_n <= 1'b1;
    end

    // state 11
    if (cycle == 10) begin
      UUT.in_valid <= 1'b0;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
    end

    // state 12
    if (cycle == 11) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b01000000;
      UUT.rst_n <= 1'b1;
    end

    // state 13
    if (cycle == 12) begin
      UUT.in_valid <= 1'b0;
      UUT.out_ready <= 1'b1;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b1;
    end

    // state 14
    if (cycle == 13) begin
      UUT.in_valid <= 1'b1;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00001000;
      UUT.rst_n <= 1'b1;
    end

    // state 15
    if (cycle == 14) begin
      UUT.in_valid <= 1'b0;
      UUT.out_ready <= 1'b0;
      UUT.in_data <= 8'b00000000;
      UUT.rst_n <= 1'b0;
    end

    genclock <= cycle < 15;
    cycle <= cycle + 1;
  end
endmodule
