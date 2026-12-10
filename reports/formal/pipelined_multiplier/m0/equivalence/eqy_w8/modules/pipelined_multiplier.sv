module miter (
  input  [  0:0] \__pi_a[0] ,
  input  [  0:0] \__pi_a[1] ,
  input  [  0:0] \__pi_a[2] ,
  input  [  0:0] \__pi_a[3] ,
  input  [  0:0] \__pi_a[4] ,
  input  [  0:0] \__pi_a[5] ,
  input  [  0:0] \__pi_a[6] ,
  input  [  0:0] \__pi_a[7] ,
  input  [  0:0] \__pi_b[0] ,
  input  [  0:0] \__pi_b[1] ,
  input  [  0:0] \__pi_b[2] ,
  input  [  0:0] \__pi_b[3] ,
  input  [  0:0] \__pi_b[4] ,
  input  [  0:0] \__pi_b[5] ,
  input  [  0:0] \__pi_b[6] ,
  input  [  0:0] \__pi_b[7] ,
  input  [  0:0] \__pi_clk ,
  input  [  0:0] \__pi_in_valid ,
  input  [  0:0] \__pi_rst_n ,
`ifdef DIRECT_CROSS_POINTS
`else
`endif
  output [  0:0] \__mp_a_extended[0]__gold ,
  output [  0:0] \__mp_a_extended[10]__gold ,
  output [  0:0] \__mp_a_extended[11]__gold ,
  output [  0:0] \__mp_a_extended[12]__gold ,
  output [  0:0] \__mp_a_extended[13]__gold ,
  output [  0:0] \__mp_a_extended[14]__gold ,
  output [  0:0] \__mp_a_extended[15]__gold ,
  output [  0:0] \__mp_a_extended[1]__gold ,
  output [  0:0] \__mp_a_extended[2]__gold ,
  output [  0:0] \__mp_a_extended[3]__gold ,
  output [  0:0] \__mp_a_extended[4]__gold ,
  output [  0:0] \__mp_a_extended[5]__gold ,
  output [  0:0] \__mp_a_extended[6]__gold ,
  output [  0:0] \__mp_a_extended[7]__gold ,
  output [  0:0] \__mp_a_extended[8]__gold ,
  output [  0:0] \__mp_a_extended[9]__gold ,
  output [  0:0] \__mp_b_high_extended[0]__gold ,
  output [  0:0] \__mp_b_high_extended[1]__gold ,
  output [  0:0] \__mp_b_high_extended[2]__gold ,
  output [  0:0] \__mp_b_high_extended[3]__gold ,
  output [  0:0] \__mp_b_low_extended[0]__gold ,
  output [  0:0] \__mp_b_low_extended[1]__gold ,
  output [  0:0] \__mp_b_low_extended[2]__gold ,
  output [  0:0] \__mp_b_low_extended[3]__gold ,
  output [  0:0] \__mp_partial_high_q[0]__gold ,
  output [  0:0] \__mp_partial_high_q[10]__gold ,
  output [  0:0] \__mp_partial_high_q[11]__gold ,
  output [  0:0] \__mp_partial_high_q[1]__gold ,
  output [  0:0] \__mp_partial_high_q[2]__gold ,
  output [  0:0] \__mp_partial_high_q[3]__gold ,
  output [  0:0] \__mp_partial_high_q[4]__gold ,
  output [  0:0] \__mp_partial_high_q[5]__gold ,
  output [  0:0] \__mp_partial_high_q[6]__gold ,
  output [  0:0] \__mp_partial_high_q[7]__gold ,
  output [  0:0] \__mp_partial_high_q[8]__gold ,
  output [  0:0] \__mp_partial_high_q[9]__gold ,
  output [  0:0] \__mp_partial_low_q[0]__gold ,
  output [  0:0] \__mp_partial_low_q[10]__gold ,
  output [  0:0] \__mp_partial_low_q[11]__gold ,
  output [  0:0] \__mp_partial_low_q[1]__gold ,
  output [  0:0] \__mp_partial_low_q[2]__gold ,
  output [  0:0] \__mp_partial_low_q[3]__gold ,
  output [  0:0] \__mp_partial_low_q[4]__gold ,
  output [  0:0] \__mp_partial_low_q[5]__gold ,
  output [  0:0] \__mp_partial_low_q[6]__gold ,
  output [  0:0] \__mp_partial_low_q[7]__gold ,
  output [  0:0] \__mp_partial_low_q[8]__gold ,
  output [  0:0] \__mp_partial_low_q[9]__gold ,
  output [  0:0] \__mp_partial_valid_q__gold ,
  output [  0:0] \__mp_a_extended[0]__gate ,
  output [  0:0] \__mp_a_extended[10]__gate ,
  output [  0:0] \__mp_a_extended[11]__gate ,
  output [  0:0] \__mp_a_extended[12]__gate ,
  output [  0:0] \__mp_a_extended[13]__gate ,
  output [  0:0] \__mp_a_extended[14]__gate ,
  output [  0:0] \__mp_a_extended[15]__gate ,
  output [  0:0] \__mp_a_extended[1]__gate ,
  output [  0:0] \__mp_a_extended[2]__gate ,
  output [  0:0] \__mp_a_extended[3]__gate ,
  output [  0:0] \__mp_a_extended[4]__gate ,
  output [  0:0] \__mp_a_extended[5]__gate ,
  output [  0:0] \__mp_a_extended[6]__gate ,
  output [  0:0] \__mp_a_extended[7]__gate ,
  output [  0:0] \__mp_a_extended[8]__gate ,
  output [  0:0] \__mp_a_extended[9]__gate ,
  output [  0:0] \__mp_b_high_extended[0]__gate ,
  output [  0:0] \__mp_b_high_extended[1]__gate ,
  output [  0:0] \__mp_b_high_extended[2]__gate ,
  output [  0:0] \__mp_b_high_extended[3]__gate ,
  output [  0:0] \__mp_b_low_extended[0]__gate ,
  output [  0:0] \__mp_b_low_extended[1]__gate ,
  output [  0:0] \__mp_b_low_extended[2]__gate ,
  output [  0:0] \__mp_b_low_extended[3]__gate ,
  output [  0:0] \__mp_partial_high_q[0]__gate ,
  output [  0:0] \__mp_partial_high_q[10]__gate ,
  output [  0:0] \__mp_partial_high_q[11]__gate ,
  output [  0:0] \__mp_partial_high_q[1]__gate ,
  output [  0:0] \__mp_partial_high_q[2]__gate ,
  output [  0:0] \__mp_partial_high_q[3]__gate ,
  output [  0:0] \__mp_partial_high_q[4]__gate ,
  output [  0:0] \__mp_partial_high_q[5]__gate ,
  output [  0:0] \__mp_partial_high_q[6]__gate ,
  output [  0:0] \__mp_partial_high_q[7]__gate ,
  output [  0:0] \__mp_partial_high_q[8]__gate ,
  output [  0:0] \__mp_partial_high_q[9]__gate ,
  output [  0:0] \__mp_partial_low_q[0]__gate ,
  output [  0:0] \__mp_partial_low_q[10]__gate ,
  output [  0:0] \__mp_partial_low_q[11]__gate ,
  output [  0:0] \__mp_partial_low_q[1]__gate ,
  output [  0:0] \__mp_partial_low_q[2]__gate ,
  output [  0:0] \__mp_partial_low_q[3]__gate ,
  output [  0:0] \__mp_partial_low_q[4]__gate ,
  output [  0:0] \__mp_partial_low_q[5]__gate ,
  output [  0:0] \__mp_partial_low_q[6]__gate ,
  output [  0:0] \__mp_partial_low_q[7]__gate ,
  output [  0:0] \__mp_partial_low_q[8]__gate ,
  output [  0:0] \__mp_partial_low_q[9]__gate ,
  output [  0:0] \__mp_partial_valid_q__gate ,
  output [  0:0] \__po_out_valid__gold ,
  output [  0:0] \__po_product[0]__gold ,
  output [  0:0] \__po_product[10]__gold ,
  output [  0:0] \__po_product[11]__gold ,
  output [  0:0] \__po_product[12]__gold ,
  output [  0:0] \__po_product[13]__gold ,
  output [  0:0] \__po_product[14]__gold ,
  output [  0:0] \__po_product[15]__gold ,
  output [  0:0] \__po_product[1]__gold ,
  output [  0:0] \__po_product[2]__gold ,
  output [  0:0] \__po_product[3]__gold ,
  output [  0:0] \__po_product[4]__gold ,
  output [  0:0] \__po_product[5]__gold ,
  output [  0:0] \__po_product[6]__gold ,
  output [  0:0] \__po_product[7]__gold ,
  output [  0:0] \__po_product[8]__gold ,
  output [  0:0] \__po_product[9]__gold ,
  output [  0:0] \__po_out_valid__gate ,
  output [  0:0] \__po_product[0]__gate ,
  output [  0:0] \__po_product[10]__gate ,
  output [  0:0] \__po_product[11]__gate ,
  output [  0:0] \__po_product[12]__gate ,
  output [  0:0] \__po_product[13]__gate ,
  output [  0:0] \__po_product[14]__gate ,
  output [  0:0] \__po_product[15]__gate ,
  output [  0:0] \__po_product[1]__gate ,
  output [  0:0] \__po_product[2]__gate ,
  output [  0:0] \__po_product[3]__gate ,
  output [  0:0] \__po_product[4]__gate ,
  output [  0:0] \__po_product[5]__gate ,
  output [  0:0] \__po_product[6]__gate ,
  output [  0:0] \__po_product[7]__gate ,
  output [  0:0] \__po_product[8]__gate ,
  output [  0:0] \__po_product[9]__gate
);
  \gold.pipelined_multiplier gold (
    .\__pi_a[0] (\__pi_a[0] ),
    .\__pi_a[1] (\__pi_a[1] ),
    .\__pi_a[2] (\__pi_a[2] ),
    .\__pi_a[3] (\__pi_a[3] ),
    .\__pi_a[4] (\__pi_a[4] ),
    .\__pi_a[5] (\__pi_a[5] ),
    .\__pi_a[6] (\__pi_a[6] ),
    .\__pi_a[7] (\__pi_a[7] ),
    .\__pi_b[0] (\__pi_b[0] ),
    .\__pi_b[1] (\__pi_b[1] ),
    .\__pi_b[2] (\__pi_b[2] ),
    .\__pi_b[3] (\__pi_b[3] ),
    .\__pi_b[4] (\__pi_b[4] ),
    .\__pi_b[5] (\__pi_b[5] ),
    .\__pi_b[6] (\__pi_b[6] ),
    .\__pi_b[7] (\__pi_b[7] ),
    .\__pi_clk (\__pi_clk ),
    .\__pi_in_valid (\__pi_in_valid ),
    .\__pi_rst_n (\__pi_rst_n ),
`ifdef DIRECT_CROSS_POINTS
`else
`endif
    .\__mp_a_extended[0] (\__mp_a_extended[0]__gold ),
    .\__mp_a_extended[10] (\__mp_a_extended[10]__gold ),
    .\__mp_a_extended[11] (\__mp_a_extended[11]__gold ),
    .\__mp_a_extended[12] (\__mp_a_extended[12]__gold ),
    .\__mp_a_extended[13] (\__mp_a_extended[13]__gold ),
    .\__mp_a_extended[14] (\__mp_a_extended[14]__gold ),
    .\__mp_a_extended[15] (\__mp_a_extended[15]__gold ),
    .\__mp_a_extended[1] (\__mp_a_extended[1]__gold ),
    .\__mp_a_extended[2] (\__mp_a_extended[2]__gold ),
    .\__mp_a_extended[3] (\__mp_a_extended[3]__gold ),
    .\__mp_a_extended[4] (\__mp_a_extended[4]__gold ),
    .\__mp_a_extended[5] (\__mp_a_extended[5]__gold ),
    .\__mp_a_extended[6] (\__mp_a_extended[6]__gold ),
    .\__mp_a_extended[7] (\__mp_a_extended[7]__gold ),
    .\__mp_a_extended[8] (\__mp_a_extended[8]__gold ),
    .\__mp_a_extended[9] (\__mp_a_extended[9]__gold ),
    .\__mp_b_high_extended[0] (\__mp_b_high_extended[0]__gold ),
    .\__mp_b_high_extended[1] (\__mp_b_high_extended[1]__gold ),
    .\__mp_b_high_extended[2] (\__mp_b_high_extended[2]__gold ),
    .\__mp_b_high_extended[3] (\__mp_b_high_extended[3]__gold ),
    .\__mp_b_low_extended[0] (\__mp_b_low_extended[0]__gold ),
    .\__mp_b_low_extended[1] (\__mp_b_low_extended[1]__gold ),
    .\__mp_b_low_extended[2] (\__mp_b_low_extended[2]__gold ),
    .\__mp_b_low_extended[3] (\__mp_b_low_extended[3]__gold ),
    .\__mp_partial_high_q[0] (\__mp_partial_high_q[0]__gold ),
    .\__mp_partial_high_q[10] (\__mp_partial_high_q[10]__gold ),
    .\__mp_partial_high_q[11] (\__mp_partial_high_q[11]__gold ),
    .\__mp_partial_high_q[1] (\__mp_partial_high_q[1]__gold ),
    .\__mp_partial_high_q[2] (\__mp_partial_high_q[2]__gold ),
    .\__mp_partial_high_q[3] (\__mp_partial_high_q[3]__gold ),
    .\__mp_partial_high_q[4] (\__mp_partial_high_q[4]__gold ),
    .\__mp_partial_high_q[5] (\__mp_partial_high_q[5]__gold ),
    .\__mp_partial_high_q[6] (\__mp_partial_high_q[6]__gold ),
    .\__mp_partial_high_q[7] (\__mp_partial_high_q[7]__gold ),
    .\__mp_partial_high_q[8] (\__mp_partial_high_q[8]__gold ),
    .\__mp_partial_high_q[9] (\__mp_partial_high_q[9]__gold ),
    .\__mp_partial_low_q[0] (\__mp_partial_low_q[0]__gold ),
    .\__mp_partial_low_q[10] (\__mp_partial_low_q[10]__gold ),
    .\__mp_partial_low_q[11] (\__mp_partial_low_q[11]__gold ),
    .\__mp_partial_low_q[1] (\__mp_partial_low_q[1]__gold ),
    .\__mp_partial_low_q[2] (\__mp_partial_low_q[2]__gold ),
    .\__mp_partial_low_q[3] (\__mp_partial_low_q[3]__gold ),
    .\__mp_partial_low_q[4] (\__mp_partial_low_q[4]__gold ),
    .\__mp_partial_low_q[5] (\__mp_partial_low_q[5]__gold ),
    .\__mp_partial_low_q[6] (\__mp_partial_low_q[6]__gold ),
    .\__mp_partial_low_q[7] (\__mp_partial_low_q[7]__gold ),
    .\__mp_partial_low_q[8] (\__mp_partial_low_q[8]__gold ),
    .\__mp_partial_low_q[9] (\__mp_partial_low_q[9]__gold ),
    .\__mp_partial_valid_q (\__mp_partial_valid_q__gold ),
    .\__po_out_valid (\__po_out_valid__gold ),
    .\__po_product[0] (\__po_product[0]__gold ),
    .\__po_product[10] (\__po_product[10]__gold ),
    .\__po_product[11] (\__po_product[11]__gold ),
    .\__po_product[12] (\__po_product[12]__gold ),
    .\__po_product[13] (\__po_product[13]__gold ),
    .\__po_product[14] (\__po_product[14]__gold ),
    .\__po_product[15] (\__po_product[15]__gold ),
    .\__po_product[1] (\__po_product[1]__gold ),
    .\__po_product[2] (\__po_product[2]__gold ),
    .\__po_product[3] (\__po_product[3]__gold ),
    .\__po_product[4] (\__po_product[4]__gold ),
    .\__po_product[5] (\__po_product[5]__gold ),
    .\__po_product[6] (\__po_product[6]__gold ),
    .\__po_product[7] (\__po_product[7]__gold ),
    .\__po_product[8] (\__po_product[8]__gold ),
    .\__po_product[9] (\__po_product[9]__gold )
  );
  \gate.pipelined_multiplier gate (
    .\__pi_a[0] (\__pi_a[0] ),
    .\__pi_a[1] (\__pi_a[1] ),
    .\__pi_a[2] (\__pi_a[2] ),
    .\__pi_a[3] (\__pi_a[3] ),
    .\__pi_a[4] (\__pi_a[4] ),
    .\__pi_a[5] (\__pi_a[5] ),
    .\__pi_a[6] (\__pi_a[6] ),
    .\__pi_a[7] (\__pi_a[7] ),
    .\__pi_b[0] (\__pi_b[0] ),
    .\__pi_b[1] (\__pi_b[1] ),
    .\__pi_b[2] (\__pi_b[2] ),
    .\__pi_b[3] (\__pi_b[3] ),
    .\__pi_b[4] (\__pi_b[4] ),
    .\__pi_b[5] (\__pi_b[5] ),
    .\__pi_b[6] (\__pi_b[6] ),
    .\__pi_b[7] (\__pi_b[7] ),
    .\__pi_clk (\__pi_clk ),
    .\__pi_in_valid (\__pi_in_valid ),
    .\__pi_rst_n (\__pi_rst_n ),
`ifdef DIRECT_CROSS_POINTS
`else
`endif
    .\__mp_a_extended[0] (\__mp_a_extended[0]__gate ),
    .\__mp_a_extended[10] (\__mp_a_extended[10]__gate ),
    .\__mp_a_extended[11] (\__mp_a_extended[11]__gate ),
    .\__mp_a_extended[12] (\__mp_a_extended[12]__gate ),
    .\__mp_a_extended[13] (\__mp_a_extended[13]__gate ),
    .\__mp_a_extended[14] (\__mp_a_extended[14]__gate ),
    .\__mp_a_extended[15] (\__mp_a_extended[15]__gate ),
    .\__mp_a_extended[1] (\__mp_a_extended[1]__gate ),
    .\__mp_a_extended[2] (\__mp_a_extended[2]__gate ),
    .\__mp_a_extended[3] (\__mp_a_extended[3]__gate ),
    .\__mp_a_extended[4] (\__mp_a_extended[4]__gate ),
    .\__mp_a_extended[5] (\__mp_a_extended[5]__gate ),
    .\__mp_a_extended[6] (\__mp_a_extended[6]__gate ),
    .\__mp_a_extended[7] (\__mp_a_extended[7]__gate ),
    .\__mp_a_extended[8] (\__mp_a_extended[8]__gate ),
    .\__mp_a_extended[9] (\__mp_a_extended[9]__gate ),
    .\__mp_b_high_extended[0] (\__mp_b_high_extended[0]__gate ),
    .\__mp_b_high_extended[1] (\__mp_b_high_extended[1]__gate ),
    .\__mp_b_high_extended[2] (\__mp_b_high_extended[2]__gate ),
    .\__mp_b_high_extended[3] (\__mp_b_high_extended[3]__gate ),
    .\__mp_b_low_extended[0] (\__mp_b_low_extended[0]__gate ),
    .\__mp_b_low_extended[1] (\__mp_b_low_extended[1]__gate ),
    .\__mp_b_low_extended[2] (\__mp_b_low_extended[2]__gate ),
    .\__mp_b_low_extended[3] (\__mp_b_low_extended[3]__gate ),
    .\__mp_partial_high_q[0] (\__mp_partial_high_q[0]__gate ),
    .\__mp_partial_high_q[10] (\__mp_partial_high_q[10]__gate ),
    .\__mp_partial_high_q[11] (\__mp_partial_high_q[11]__gate ),
    .\__mp_partial_high_q[1] (\__mp_partial_high_q[1]__gate ),
    .\__mp_partial_high_q[2] (\__mp_partial_high_q[2]__gate ),
    .\__mp_partial_high_q[3] (\__mp_partial_high_q[3]__gate ),
    .\__mp_partial_high_q[4] (\__mp_partial_high_q[4]__gate ),
    .\__mp_partial_high_q[5] (\__mp_partial_high_q[5]__gate ),
    .\__mp_partial_high_q[6] (\__mp_partial_high_q[6]__gate ),
    .\__mp_partial_high_q[7] (\__mp_partial_high_q[7]__gate ),
    .\__mp_partial_high_q[8] (\__mp_partial_high_q[8]__gate ),
    .\__mp_partial_high_q[9] (\__mp_partial_high_q[9]__gate ),
    .\__mp_partial_low_q[0] (\__mp_partial_low_q[0]__gate ),
    .\__mp_partial_low_q[10] (\__mp_partial_low_q[10]__gate ),
    .\__mp_partial_low_q[11] (\__mp_partial_low_q[11]__gate ),
    .\__mp_partial_low_q[1] (\__mp_partial_low_q[1]__gate ),
    .\__mp_partial_low_q[2] (\__mp_partial_low_q[2]__gate ),
    .\__mp_partial_low_q[3] (\__mp_partial_low_q[3]__gate ),
    .\__mp_partial_low_q[4] (\__mp_partial_low_q[4]__gate ),
    .\__mp_partial_low_q[5] (\__mp_partial_low_q[5]__gate ),
    .\__mp_partial_low_q[6] (\__mp_partial_low_q[6]__gate ),
    .\__mp_partial_low_q[7] (\__mp_partial_low_q[7]__gate ),
    .\__mp_partial_low_q[8] (\__mp_partial_low_q[8]__gate ),
    .\__mp_partial_low_q[9] (\__mp_partial_low_q[9]__gate ),
    .\__mp_partial_valid_q (\__mp_partial_valid_q__gate ),
    .\__po_out_valid (\__po_out_valid__gate ),
    .\__po_product[0] (\__po_product[0]__gate ),
    .\__po_product[10] (\__po_product[10]__gate ),
    .\__po_product[11] (\__po_product[11]__gate ),
    .\__po_product[12] (\__po_product[12]__gate ),
    .\__po_product[13] (\__po_product[13]__gate ),
    .\__po_product[14] (\__po_product[14]__gate ),
    .\__po_product[15] (\__po_product[15]__gate ),
    .\__po_product[1] (\__po_product[1]__gate ),
    .\__po_product[2] (\__po_product[2]__gate ),
    .\__po_product[3] (\__po_product[3]__gate ),
    .\__po_product[4] (\__po_product[4]__gate ),
    .\__po_product[5] (\__po_product[5]__gate ),
    .\__po_product[6] (\__po_product[6]__gate ),
    .\__po_product[7] (\__po_product[7]__gate ),
    .\__po_product[8] (\__po_product[8]__gate ),
    .\__po_product[9] (\__po_product[9]__gate )
  );
`ifdef ASSUME_DEFINED_INPUTS
  miter_def_prop #(1, "assume") \__pi_a[0]__assume (\__pi_a[0] );
  miter_def_prop #(1, "assume") \__pi_a[1]__assume (\__pi_a[1] );
  miter_def_prop #(1, "assume") \__pi_a[2]__assume (\__pi_a[2] );
  miter_def_prop #(1, "assume") \__pi_a[3]__assume (\__pi_a[3] );
  miter_def_prop #(1, "assume") \__pi_a[4]__assume (\__pi_a[4] );
  miter_def_prop #(1, "assume") \__pi_a[5]__assume (\__pi_a[5] );
  miter_def_prop #(1, "assume") \__pi_a[6]__assume (\__pi_a[6] );
  miter_def_prop #(1, "assume") \__pi_a[7]__assume (\__pi_a[7] );
  miter_def_prop #(1, "assume") \__pi_b[0]__assume (\__pi_b[0] );
  miter_def_prop #(1, "assume") \__pi_b[1]__assume (\__pi_b[1] );
  miter_def_prop #(1, "assume") \__pi_b[2]__assume (\__pi_b[2] );
  miter_def_prop #(1, "assume") \__pi_b[3]__assume (\__pi_b[3] );
  miter_def_prop #(1, "assume") \__pi_b[4]__assume (\__pi_b[4] );
  miter_def_prop #(1, "assume") \__pi_b[5]__assume (\__pi_b[5] );
  miter_def_prop #(1, "assume") \__pi_b[6]__assume (\__pi_b[6] );
  miter_def_prop #(1, "assume") \__pi_b[7]__assume (\__pi_b[7] );
  miter_def_prop #(1, "assume") \__pi_clk__assume (\__pi_clk );
  miter_def_prop #(1, "assume") \__pi_in_valid__assume (\__pi_in_valid );
  miter_def_prop #(1, "assume") \__pi_rst_n__assume (\__pi_rst_n );
`endif
`ifndef DIRECT_CROSS_POINTS
`endif
`ifdef CHECK_MATCH_POINTS
  miter_cmp_prop #(1, "assert") \__mp_a_extended[0]__assert (\__mp_a_extended[0]__gold , \__mp_a_extended[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[10]__assert (\__mp_a_extended[10]__gold , \__mp_a_extended[10]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[11]__assert (\__mp_a_extended[11]__gold , \__mp_a_extended[11]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[12]__assert (\__mp_a_extended[12]__gold , \__mp_a_extended[12]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[13]__assert (\__mp_a_extended[13]__gold , \__mp_a_extended[13]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[14]__assert (\__mp_a_extended[14]__gold , \__mp_a_extended[14]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[15]__assert (\__mp_a_extended[15]__gold , \__mp_a_extended[15]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[1]__assert (\__mp_a_extended[1]__gold , \__mp_a_extended[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[2]__assert (\__mp_a_extended[2]__gold , \__mp_a_extended[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[3]__assert (\__mp_a_extended[3]__gold , \__mp_a_extended[3]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[4]__assert (\__mp_a_extended[4]__gold , \__mp_a_extended[4]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[5]__assert (\__mp_a_extended[5]__gold , \__mp_a_extended[5]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[6]__assert (\__mp_a_extended[6]__gold , \__mp_a_extended[6]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[7]__assert (\__mp_a_extended[7]__gold , \__mp_a_extended[7]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[8]__assert (\__mp_a_extended[8]__gold , \__mp_a_extended[8]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[9]__assert (\__mp_a_extended[9]__gold , \__mp_a_extended[9]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[0]__assert (\__mp_b_high_extended[0]__gold , \__mp_b_high_extended[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[1]__assert (\__mp_b_high_extended[1]__gold , \__mp_b_high_extended[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[2]__assert (\__mp_b_high_extended[2]__gold , \__mp_b_high_extended[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[3]__assert (\__mp_b_high_extended[3]__gold , \__mp_b_high_extended[3]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[0]__assert (\__mp_b_low_extended[0]__gold , \__mp_b_low_extended[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[1]__assert (\__mp_b_low_extended[1]__gold , \__mp_b_low_extended[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[2]__assert (\__mp_b_low_extended[2]__gold , \__mp_b_low_extended[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[3]__assert (\__mp_b_low_extended[3]__gold , \__mp_b_low_extended[3]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[0]__assert (\__mp_partial_high_q[0]__gold , \__mp_partial_high_q[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[10]__assert (\__mp_partial_high_q[10]__gold , \__mp_partial_high_q[10]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[11]__assert (\__mp_partial_high_q[11]__gold , \__mp_partial_high_q[11]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[1]__assert (\__mp_partial_high_q[1]__gold , \__mp_partial_high_q[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[2]__assert (\__mp_partial_high_q[2]__gold , \__mp_partial_high_q[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[3]__assert (\__mp_partial_high_q[3]__gold , \__mp_partial_high_q[3]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[4]__assert (\__mp_partial_high_q[4]__gold , \__mp_partial_high_q[4]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[5]__assert (\__mp_partial_high_q[5]__gold , \__mp_partial_high_q[5]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[6]__assert (\__mp_partial_high_q[6]__gold , \__mp_partial_high_q[6]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[7]__assert (\__mp_partial_high_q[7]__gold , \__mp_partial_high_q[7]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[8]__assert (\__mp_partial_high_q[8]__gold , \__mp_partial_high_q[8]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[9]__assert (\__mp_partial_high_q[9]__gold , \__mp_partial_high_q[9]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[0]__assert (\__mp_partial_low_q[0]__gold , \__mp_partial_low_q[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[10]__assert (\__mp_partial_low_q[10]__gold , \__mp_partial_low_q[10]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[11]__assert (\__mp_partial_low_q[11]__gold , \__mp_partial_low_q[11]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[1]__assert (\__mp_partial_low_q[1]__gold , \__mp_partial_low_q[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[2]__assert (\__mp_partial_low_q[2]__gold , \__mp_partial_low_q[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[3]__assert (\__mp_partial_low_q[3]__gold , \__mp_partial_low_q[3]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[4]__assert (\__mp_partial_low_q[4]__gold , \__mp_partial_low_q[4]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[5]__assert (\__mp_partial_low_q[5]__gold , \__mp_partial_low_q[5]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[6]__assert (\__mp_partial_low_q[6]__gold , \__mp_partial_low_q[6]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[7]__assert (\__mp_partial_low_q[7]__gold , \__mp_partial_low_q[7]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[8]__assert (\__mp_partial_low_q[8]__gold , \__mp_partial_low_q[8]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[9]__assert (\__mp_partial_low_q[9]__gold , \__mp_partial_low_q[9]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_valid_q__assert (\__mp_partial_valid_q__gold , \__mp_partial_valid_q__gate );
`endif
`ifdef CHECK_OUTPUTS
  miter_cmp_prop #(1, "assert") \__po_out_valid__assert (\__po_out_valid__gold , \__po_out_valid__gate );
  miter_cmp_prop #(1, "assert") \__po_product[0]__assert (\__po_product[0]__gold , \__po_product[0]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[10]__assert (\__po_product[10]__gold , \__po_product[10]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[11]__assert (\__po_product[11]__gold , \__po_product[11]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[12]__assert (\__po_product[12]__gold , \__po_product[12]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[13]__assert (\__po_product[13]__gold , \__po_product[13]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[14]__assert (\__po_product[14]__gold , \__po_product[14]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[15]__assert (\__po_product[15]__gold , \__po_product[15]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[1]__assert (\__po_product[1]__gold , \__po_product[1]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[2]__assert (\__po_product[2]__gold , \__po_product[2]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[3]__assert (\__po_product[3]__gold , \__po_product[3]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[4]__assert (\__po_product[4]__gold , \__po_product[4]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[5]__assert (\__po_product[5]__gold , \__po_product[5]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[6]__assert (\__po_product[6]__gold , \__po_product[6]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[7]__assert (\__po_product[7]__gold , \__po_product[7]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[8]__assert (\__po_product[8]__gold , \__po_product[8]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[9]__assert (\__po_product[9]__gold , \__po_product[9]__gate );
`endif
`ifdef COVER_DEF_CROSS_POINTS
  `ifdef DIRECT_CROSS_POINTS
  `else
  `endif
`endif
`ifdef COVER_DEF_GOLD_MATCH_POINTS
  miter_def_prop #(1, "cover") \__mp_a_extended[0]__gold_cover (\__mp_a_extended[0]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[10]__gold_cover (\__mp_a_extended[10]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[11]__gold_cover (\__mp_a_extended[11]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[12]__gold_cover (\__mp_a_extended[12]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[13]__gold_cover (\__mp_a_extended[13]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[14]__gold_cover (\__mp_a_extended[14]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[15]__gold_cover (\__mp_a_extended[15]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[1]__gold_cover (\__mp_a_extended[1]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[2]__gold_cover (\__mp_a_extended[2]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[3]__gold_cover (\__mp_a_extended[3]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[4]__gold_cover (\__mp_a_extended[4]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[5]__gold_cover (\__mp_a_extended[5]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[6]__gold_cover (\__mp_a_extended[6]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[7]__gold_cover (\__mp_a_extended[7]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[8]__gold_cover (\__mp_a_extended[8]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[9]__gold_cover (\__mp_a_extended[9]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[0]__gold_cover (\__mp_b_high_extended[0]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[1]__gold_cover (\__mp_b_high_extended[1]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[2]__gold_cover (\__mp_b_high_extended[2]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[3]__gold_cover (\__mp_b_high_extended[3]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[0]__gold_cover (\__mp_b_low_extended[0]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[1]__gold_cover (\__mp_b_low_extended[1]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[2]__gold_cover (\__mp_b_low_extended[2]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[3]__gold_cover (\__mp_b_low_extended[3]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[0]__gold_cover (\__mp_partial_high_q[0]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[10]__gold_cover (\__mp_partial_high_q[10]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[11]__gold_cover (\__mp_partial_high_q[11]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[1]__gold_cover (\__mp_partial_high_q[1]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[2]__gold_cover (\__mp_partial_high_q[2]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[3]__gold_cover (\__mp_partial_high_q[3]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[4]__gold_cover (\__mp_partial_high_q[4]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[5]__gold_cover (\__mp_partial_high_q[5]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[6]__gold_cover (\__mp_partial_high_q[6]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[7]__gold_cover (\__mp_partial_high_q[7]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[8]__gold_cover (\__mp_partial_high_q[8]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[9]__gold_cover (\__mp_partial_high_q[9]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[0]__gold_cover (\__mp_partial_low_q[0]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[10]__gold_cover (\__mp_partial_low_q[10]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[11]__gold_cover (\__mp_partial_low_q[11]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[1]__gold_cover (\__mp_partial_low_q[1]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[2]__gold_cover (\__mp_partial_low_q[2]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[3]__gold_cover (\__mp_partial_low_q[3]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[4]__gold_cover (\__mp_partial_low_q[4]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[5]__gold_cover (\__mp_partial_low_q[5]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[6]__gold_cover (\__mp_partial_low_q[6]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[7]__gold_cover (\__mp_partial_low_q[7]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[8]__gold_cover (\__mp_partial_low_q[8]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[9]__gold_cover (\__mp_partial_low_q[9]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_valid_q__gold_cover (\__mp_partial_valid_q__gold );
`endif
`ifdef COVER_DEF_GATE_MATCH_POINTS
  miter_def_prop #(1, "cover") \__mp_a_extended[0]__gate_cover (\__mp_a_extended[0]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[10]__gate_cover (\__mp_a_extended[10]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[11]__gate_cover (\__mp_a_extended[11]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[12]__gate_cover (\__mp_a_extended[12]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[13]__gate_cover (\__mp_a_extended[13]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[14]__gate_cover (\__mp_a_extended[14]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[15]__gate_cover (\__mp_a_extended[15]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[1]__gate_cover (\__mp_a_extended[1]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[2]__gate_cover (\__mp_a_extended[2]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[3]__gate_cover (\__mp_a_extended[3]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[4]__gate_cover (\__mp_a_extended[4]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[5]__gate_cover (\__mp_a_extended[5]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[6]__gate_cover (\__mp_a_extended[6]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[7]__gate_cover (\__mp_a_extended[7]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[8]__gate_cover (\__mp_a_extended[8]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[9]__gate_cover (\__mp_a_extended[9]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[0]__gate_cover (\__mp_b_high_extended[0]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[1]__gate_cover (\__mp_b_high_extended[1]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[2]__gate_cover (\__mp_b_high_extended[2]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[3]__gate_cover (\__mp_b_high_extended[3]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[0]__gate_cover (\__mp_b_low_extended[0]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[1]__gate_cover (\__mp_b_low_extended[1]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[2]__gate_cover (\__mp_b_low_extended[2]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[3]__gate_cover (\__mp_b_low_extended[3]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[0]__gate_cover (\__mp_partial_high_q[0]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[10]__gate_cover (\__mp_partial_high_q[10]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[11]__gate_cover (\__mp_partial_high_q[11]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[1]__gate_cover (\__mp_partial_high_q[1]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[2]__gate_cover (\__mp_partial_high_q[2]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[3]__gate_cover (\__mp_partial_high_q[3]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[4]__gate_cover (\__mp_partial_high_q[4]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[5]__gate_cover (\__mp_partial_high_q[5]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[6]__gate_cover (\__mp_partial_high_q[6]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[7]__gate_cover (\__mp_partial_high_q[7]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[8]__gate_cover (\__mp_partial_high_q[8]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[9]__gate_cover (\__mp_partial_high_q[9]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[0]__gate_cover (\__mp_partial_low_q[0]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[10]__gate_cover (\__mp_partial_low_q[10]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[11]__gate_cover (\__mp_partial_low_q[11]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[1]__gate_cover (\__mp_partial_low_q[1]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[2]__gate_cover (\__mp_partial_low_q[2]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[3]__gate_cover (\__mp_partial_low_q[3]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[4]__gate_cover (\__mp_partial_low_q[4]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[5]__gate_cover (\__mp_partial_low_q[5]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[6]__gate_cover (\__mp_partial_low_q[6]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[7]__gate_cover (\__mp_partial_low_q[7]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[8]__gate_cover (\__mp_partial_low_q[8]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[9]__gate_cover (\__mp_partial_low_q[9]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_valid_q__gate_cover (\__mp_partial_valid_q__gate );
`endif
`ifdef COVER_DEF_GOLD_OUTPUTS
  miter_def_prop #(1, "cover") \__po_out_valid__gold_cover (\__po_out_valid__gold );
  miter_def_prop #(1, "cover") \__po_product[0]__gold_cover (\__po_product[0]__gold );
  miter_def_prop #(1, "cover") \__po_product[10]__gold_cover (\__po_product[10]__gold );
  miter_def_prop #(1, "cover") \__po_product[11]__gold_cover (\__po_product[11]__gold );
  miter_def_prop #(1, "cover") \__po_product[12]__gold_cover (\__po_product[12]__gold );
  miter_def_prop #(1, "cover") \__po_product[13]__gold_cover (\__po_product[13]__gold );
  miter_def_prop #(1, "cover") \__po_product[14]__gold_cover (\__po_product[14]__gold );
  miter_def_prop #(1, "cover") \__po_product[15]__gold_cover (\__po_product[15]__gold );
  miter_def_prop #(1, "cover") \__po_product[1]__gold_cover (\__po_product[1]__gold );
  miter_def_prop #(1, "cover") \__po_product[2]__gold_cover (\__po_product[2]__gold );
  miter_def_prop #(1, "cover") \__po_product[3]__gold_cover (\__po_product[3]__gold );
  miter_def_prop #(1, "cover") \__po_product[4]__gold_cover (\__po_product[4]__gold );
  miter_def_prop #(1, "cover") \__po_product[5]__gold_cover (\__po_product[5]__gold );
  miter_def_prop #(1, "cover") \__po_product[6]__gold_cover (\__po_product[6]__gold );
  miter_def_prop #(1, "cover") \__po_product[7]__gold_cover (\__po_product[7]__gold );
  miter_def_prop #(1, "cover") \__po_product[8]__gold_cover (\__po_product[8]__gold );
  miter_def_prop #(1, "cover") \__po_product[9]__gold_cover (\__po_product[9]__gold );
`endif
`ifdef COVER_DEF_GATE_OUTPUTS
  miter_def_prop #(1, "cover") \__po_out_valid__gate_cover (\__po_out_valid__gate );
  miter_def_prop #(1, "cover") \__po_product[0]__gate_cover (\__po_product[0]__gate );
  miter_def_prop #(1, "cover") \__po_product[10]__gate_cover (\__po_product[10]__gate );
  miter_def_prop #(1, "cover") \__po_product[11]__gate_cover (\__po_product[11]__gate );
  miter_def_prop #(1, "cover") \__po_product[12]__gate_cover (\__po_product[12]__gate );
  miter_def_prop #(1, "cover") \__po_product[13]__gate_cover (\__po_product[13]__gate );
  miter_def_prop #(1, "cover") \__po_product[14]__gate_cover (\__po_product[14]__gate );
  miter_def_prop #(1, "cover") \__po_product[15]__gate_cover (\__po_product[15]__gate );
  miter_def_prop #(1, "cover") \__po_product[1]__gate_cover (\__po_product[1]__gate );
  miter_def_prop #(1, "cover") \__po_product[2]__gate_cover (\__po_product[2]__gate );
  miter_def_prop #(1, "cover") \__po_product[3]__gate_cover (\__po_product[3]__gate );
  miter_def_prop #(1, "cover") \__po_product[4]__gate_cover (\__po_product[4]__gate );
  miter_def_prop #(1, "cover") \__po_product[5]__gate_cover (\__po_product[5]__gate );
  miter_def_prop #(1, "cover") \__po_product[6]__gate_cover (\__po_product[6]__gate );
  miter_def_prop #(1, "cover") \__po_product[7]__gate_cover (\__po_product[7]__gate );
  miter_def_prop #(1, "cover") \__po_product[8]__gate_cover (\__po_product[8]__gate );
  miter_def_prop #(1, "cover") \__po_product[9]__gate_cover (\__po_product[9]__gate );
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
module \gold.pipelined_multiplier (
  input  [  0:0] \__pi_a[0] ,
  input  [  0:0] \__pi_a[1] ,
  input  [  0:0] \__pi_a[2] ,
  input  [  0:0] \__pi_a[3] ,
  input  [  0:0] \__pi_a[4] ,
  input  [  0:0] \__pi_a[5] ,
  input  [  0:0] \__pi_a[6] ,
  input  [  0:0] \__pi_a[7] ,
  input  [  0:0] \__pi_b[0] ,
  input  [  0:0] \__pi_b[1] ,
  input  [  0:0] \__pi_b[2] ,
  input  [  0:0] \__pi_b[3] ,
  input  [  0:0] \__pi_b[4] ,
  input  [  0:0] \__pi_b[5] ,
  input  [  0:0] \__pi_b[6] ,
  input  [  0:0] \__pi_b[7] ,
  input  [  0:0] \__pi_clk ,
  input  [  0:0] \__pi_in_valid ,
  input  [  0:0] \__pi_rst_n ,
  output [  0:0] \__mp_a_extended[0] ,
  output [  0:0] \__mp_a_extended[10] ,
  output [  0:0] \__mp_a_extended[11] ,
  output [  0:0] \__mp_a_extended[12] ,
  output [  0:0] \__mp_a_extended[13] ,
  output [  0:0] \__mp_a_extended[14] ,
  output [  0:0] \__mp_a_extended[15] ,
  output [  0:0] \__mp_a_extended[1] ,
  output [  0:0] \__mp_a_extended[2] ,
  output [  0:0] \__mp_a_extended[3] ,
  output [  0:0] \__mp_a_extended[4] ,
  output [  0:0] \__mp_a_extended[5] ,
  output [  0:0] \__mp_a_extended[6] ,
  output [  0:0] \__mp_a_extended[7] ,
  output [  0:0] \__mp_a_extended[8] ,
  output [  0:0] \__mp_a_extended[9] ,
  output [  0:0] \__mp_b_high_extended[0] ,
  output [  0:0] \__mp_b_high_extended[1] ,
  output [  0:0] \__mp_b_high_extended[2] ,
  output [  0:0] \__mp_b_high_extended[3] ,
  output [  0:0] \__mp_b_low_extended[0] ,
  output [  0:0] \__mp_b_low_extended[1] ,
  output [  0:0] \__mp_b_low_extended[2] ,
  output [  0:0] \__mp_b_low_extended[3] ,
  output [  0:0] \__mp_partial_high_q[0] ,
  output [  0:0] \__mp_partial_high_q[10] ,
  output [  0:0] \__mp_partial_high_q[11] ,
  output [  0:0] \__mp_partial_high_q[1] ,
  output [  0:0] \__mp_partial_high_q[2] ,
  output [  0:0] \__mp_partial_high_q[3] ,
  output [  0:0] \__mp_partial_high_q[4] ,
  output [  0:0] \__mp_partial_high_q[5] ,
  output [  0:0] \__mp_partial_high_q[6] ,
  output [  0:0] \__mp_partial_high_q[7] ,
  output [  0:0] \__mp_partial_high_q[8] ,
  output [  0:0] \__mp_partial_high_q[9] ,
  output [  0:0] \__mp_partial_low_q[0] ,
  output [  0:0] \__mp_partial_low_q[10] ,
  output [  0:0] \__mp_partial_low_q[11] ,
  output [  0:0] \__mp_partial_low_q[1] ,
  output [  0:0] \__mp_partial_low_q[2] ,
  output [  0:0] \__mp_partial_low_q[3] ,
  output [  0:0] \__mp_partial_low_q[4] ,
  output [  0:0] \__mp_partial_low_q[5] ,
  output [  0:0] \__mp_partial_low_q[6] ,
  output [  0:0] \__mp_partial_low_q[7] ,
  output [  0:0] \__mp_partial_low_q[8] ,
  output [  0:0] \__mp_partial_low_q[9] ,
  output [  0:0] \__mp_partial_valid_q ,
  output [  0:0] \__po_out_valid ,
  output [  0:0] \__po_product[0] ,
  output [  0:0] \__po_product[10] ,
  output [  0:0] \__po_product[11] ,
  output [  0:0] \__po_product[12] ,
  output [  0:0] \__po_product[13] ,
  output [  0:0] \__po_product[14] ,
  output [  0:0] \__po_product[15] ,
  output [  0:0] \__po_product[1] ,
  output [  0:0] \__po_product[2] ,
  output [  0:0] \__po_product[3] ,
  output [  0:0] \__po_product[4] ,
  output [  0:0] \__po_product[5] ,
  output [  0:0] \__po_product[6] ,
  output [  0:0] \__po_product[7] ,
  output [  0:0] \__po_product[8] ,
  output [  0:0] \__po_product[9]
);
endmodule
module \gate.pipelined_multiplier (
  input  [  0:0] \__pi_a[0] ,
  input  [  0:0] \__pi_a[1] ,
  input  [  0:0] \__pi_a[2] ,
  input  [  0:0] \__pi_a[3] ,
  input  [  0:0] \__pi_a[4] ,
  input  [  0:0] \__pi_a[5] ,
  input  [  0:0] \__pi_a[6] ,
  input  [  0:0] \__pi_a[7] ,
  input  [  0:0] \__pi_b[0] ,
  input  [  0:0] \__pi_b[1] ,
  input  [  0:0] \__pi_b[2] ,
  input  [  0:0] \__pi_b[3] ,
  input  [  0:0] \__pi_b[4] ,
  input  [  0:0] \__pi_b[5] ,
  input  [  0:0] \__pi_b[6] ,
  input  [  0:0] \__pi_b[7] ,
  input  [  0:0] \__pi_clk ,
  input  [  0:0] \__pi_in_valid ,
  input  [  0:0] \__pi_rst_n ,
  output [  0:0] \__mp_a_extended[0] ,
  output [  0:0] \__mp_a_extended[10] ,
  output [  0:0] \__mp_a_extended[11] ,
  output [  0:0] \__mp_a_extended[12] ,
  output [  0:0] \__mp_a_extended[13] ,
  output [  0:0] \__mp_a_extended[14] ,
  output [  0:0] \__mp_a_extended[15] ,
  output [  0:0] \__mp_a_extended[1] ,
  output [  0:0] \__mp_a_extended[2] ,
  output [  0:0] \__mp_a_extended[3] ,
  output [  0:0] \__mp_a_extended[4] ,
  output [  0:0] \__mp_a_extended[5] ,
  output [  0:0] \__mp_a_extended[6] ,
  output [  0:0] \__mp_a_extended[7] ,
  output [  0:0] \__mp_a_extended[8] ,
  output [  0:0] \__mp_a_extended[9] ,
  output [  0:0] \__mp_b_high_extended[0] ,
  output [  0:0] \__mp_b_high_extended[1] ,
  output [  0:0] \__mp_b_high_extended[2] ,
  output [  0:0] \__mp_b_high_extended[3] ,
  output [  0:0] \__mp_b_low_extended[0] ,
  output [  0:0] \__mp_b_low_extended[1] ,
  output [  0:0] \__mp_b_low_extended[2] ,
  output [  0:0] \__mp_b_low_extended[3] ,
  output [  0:0] \__mp_partial_high_q[0] ,
  output [  0:0] \__mp_partial_high_q[10] ,
  output [  0:0] \__mp_partial_high_q[11] ,
  output [  0:0] \__mp_partial_high_q[1] ,
  output [  0:0] \__mp_partial_high_q[2] ,
  output [  0:0] \__mp_partial_high_q[3] ,
  output [  0:0] \__mp_partial_high_q[4] ,
  output [  0:0] \__mp_partial_high_q[5] ,
  output [  0:0] \__mp_partial_high_q[6] ,
  output [  0:0] \__mp_partial_high_q[7] ,
  output [  0:0] \__mp_partial_high_q[8] ,
  output [  0:0] \__mp_partial_high_q[9] ,
  output [  0:0] \__mp_partial_low_q[0] ,
  output [  0:0] \__mp_partial_low_q[10] ,
  output [  0:0] \__mp_partial_low_q[11] ,
  output [  0:0] \__mp_partial_low_q[1] ,
  output [  0:0] \__mp_partial_low_q[2] ,
  output [  0:0] \__mp_partial_low_q[3] ,
  output [  0:0] \__mp_partial_low_q[4] ,
  output [  0:0] \__mp_partial_low_q[5] ,
  output [  0:0] \__mp_partial_low_q[6] ,
  output [  0:0] \__mp_partial_low_q[7] ,
  output [  0:0] \__mp_partial_low_q[8] ,
  output [  0:0] \__mp_partial_low_q[9] ,
  output [  0:0] \__mp_partial_valid_q ,
  output [  0:0] \__po_out_valid ,
  output [  0:0] \__po_product[0] ,
  output [  0:0] \__po_product[10] ,
  output [  0:0] \__po_product[11] ,
  output [  0:0] \__po_product[12] ,
  output [  0:0] \__po_product[13] ,
  output [  0:0] \__po_product[14] ,
  output [  0:0] \__po_product[15] ,
  output [  0:0] \__po_product[1] ,
  output [  0:0] \__po_product[2] ,
  output [  0:0] \__po_product[3] ,
  output [  0:0] \__po_product[4] ,
  output [  0:0] \__po_product[5] ,
  output [  0:0] \__po_product[6] ,
  output [  0:0] \__po_product[7] ,
  output [  0:0] \__po_product[8] ,
  output [  0:0] \__po_product[9]
);
endmodule
