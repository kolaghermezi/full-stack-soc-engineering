module miter (
  input  [  0:0] \__pi_b[29] ,
`ifdef DIRECT_CROSS_POINTS
`else
`endif
  output [  0:0] \__po_b_high_extended[13]__gold ,
  output [  0:0] \__po_b_high_extended[13]__gate
);
  \gold.pipelined_multiplier.b_high_extended.13 gold (
    .\__pi_b[29] (\__pi_b[29] ),
`ifdef DIRECT_CROSS_POINTS
`else
`endif
    .\__po_b_high_extended[13] (\__po_b_high_extended[13]__gold )
  );
  \gate.pipelined_multiplier.b_high_extended.13 gate (
    .\__pi_b[29] (\__pi_b[29] ),
`ifdef DIRECT_CROSS_POINTS
`else
`endif
    .\__po_b_high_extended[13] (\__po_b_high_extended[13]__gate )
  );
`ifdef ASSUME_DEFINED_INPUTS
  miter_def_prop #(1, "assume") \__pi_b[29]__assume (\__pi_b[29] );
`endif
`ifndef DIRECT_CROSS_POINTS
`endif
`ifdef CHECK_MATCH_POINTS
`endif
`ifdef CHECK_OUTPUTS
  miter_cmp_prop #(1, "assert") \__po_b_high_extended[13]__assert (\__po_b_high_extended[13]__gold , \__po_b_high_extended[13]__gate );
`endif
`ifdef COVER_DEF_CROSS_POINTS
  `ifdef DIRECT_CROSS_POINTS
  `else
  `endif
`endif
`ifdef COVER_DEF_GOLD_MATCH_POINTS
`endif
`ifdef COVER_DEF_GATE_MATCH_POINTS
`endif
`ifdef COVER_DEF_GOLD_OUTPUTS
  miter_def_prop #(1, "cover") \__po_b_high_extended[13]__gold_cover (\__po_b_high_extended[13]__gold );
`endif
`ifdef COVER_DEF_GATE_OUTPUTS
  miter_def_prop #(1, "cover") \__po_b_high_extended[13]__gate_cover (\__po_b_high_extended[13]__gate );
`endif
endmodule
module miter_cmp_prop #(parameter WIDTH=1, parameter TYPE="assert") (input [WIDTH-1:0] in_gold, in_gate);
  reg okay;
  integer i;
  always @* begin
    okay = 1;
    for (i = 0; i < WIDTH; i = i+1)
      okay = okay && (in_gold[i] === 1'bx || in_gold[i] === in_gate[i]);
  end
  generate
    if (TYPE == "assert") always @* assert(okay);
    if (TYPE == "assume") always @* assume(okay);
    if (TYPE == "cover")  always @* cover(okay);
  endgenerate
endmodule
module miter_def_prop #(parameter WIDTH=1, parameter TYPE="assert") (input [WIDTH-1:0] in);
  wire okay = ^in !== 1'bx;
  generate
    if (TYPE == "assert") always @* assert(okay);
    if (TYPE == "assume") always @* assume(okay);
    if (TYPE == "cover")  always @* cover(okay);
  endgenerate
endmodule
module \gold.pipelined_multiplier.b_high_extended.13 (
  input  [  0:0] \__pi_b[29] ,
  output [  0:0] \__po_b_high_extended[13]
);
endmodule
module \gate.pipelined_multiplier.b_high_extended.13 (
  input  [  0:0] \__pi_b[29] ,
  output [  0:0] \__po_b_high_extended[13]
);
endmodule
