module miter (
  input  [  0:0] \__pi_a_extended[0] ,
  input  [  0:0] \__pi_a_extended[10] ,
  input  [  0:0] \__pi_a_extended[11] ,
  input  [  0:0] \__pi_a_extended[12] ,
  input  [  0:0] \__pi_a_extended[13] ,
  input  [  0:0] \__pi_a_extended[14] ,
  input  [  0:0] \__pi_a_extended[15] ,
  input  [  0:0] \__pi_a_extended[1] ,
  input  [  0:0] \__pi_a_extended[2] ,
  input  [  0:0] \__pi_a_extended[3] ,
  input  [  0:0] \__pi_a_extended[4] ,
  input  [  0:0] \__pi_a_extended[5] ,
  input  [  0:0] \__pi_a_extended[6] ,
  input  [  0:0] \__pi_a_extended[7] ,
  input  [  0:0] \__pi_a_extended[8] ,
  input  [  0:0] \__pi_a_extended[9] ,
  input  [  0:0] \__pi_b_low_extended[0] ,
  input  [  0:0] \__pi_b_low_extended[1] ,
  input  [  0:0] \__pi_b_low_extended[2] ,
  input  [  0:0] \__pi_b_low_extended[3] ,
  input  [  0:0] \__pi_b_low_extended[4] ,
  input  [  0:0] \__pi_b_low_extended[5] ,
  input  [  0:0] \__pi_b_low_extended[6] ,
  input  [  0:0] \__pi_b_low_extended[7] ,
  input  [  0:0] \__pi_clk ,
  input  [  0:0] \__pi_in_valid ,
  input  [  0:0] \__pi_partial_high_q[0] ,
  input  [  0:0] \__pi_partial_high_q[10] ,
  input  [  0:0] \__pi_partial_high_q[11] ,
  input  [  0:0] \__pi_partial_high_q[12] ,
  input  [  0:0] \__pi_partial_high_q[13] ,
  input  [  0:0] \__pi_partial_high_q[14] ,
  input  [  0:0] \__pi_partial_high_q[15] ,
  input  [  0:0] \__pi_partial_high_q[16] ,
  input  [  0:0] \__pi_partial_high_q[17] ,
  input  [  0:0] \__pi_partial_high_q[18] ,
  input  [  0:0] \__pi_partial_high_q[19] ,
  input  [  0:0] \__pi_partial_high_q[1] ,
  input  [  0:0] \__pi_partial_high_q[20] ,
  input  [  0:0] \__pi_partial_high_q[21] ,
  input  [  0:0] \__pi_partial_high_q[22] ,
  input  [  0:0] \__pi_partial_high_q[23] ,
  input  [  0:0] \__pi_partial_high_q[2] ,
  input  [  0:0] \__pi_partial_high_q[3] ,
  input  [  0:0] \__pi_partial_high_q[4] ,
  input  [  0:0] \__pi_partial_high_q[5] ,
  input  [  0:0] \__pi_partial_high_q[6] ,
  input  [  0:0] \__pi_partial_high_q[7] ,
  input  [  0:0] \__pi_partial_high_q[8] ,
  input  [  0:0] \__pi_partial_high_q[9] ,
  input  [  0:0] \__pi_partial_low_q[0] ,
  input  [  0:0] \__pi_partial_low_q[10] ,
  input  [  0:0] \__pi_partial_low_q[11] ,
  input  [  0:0] \__pi_partial_low_q[12] ,
  input  [  0:0] \__pi_partial_low_q[13] ,
  input  [  0:0] \__pi_partial_low_q[14] ,
  input  [  0:0] \__pi_partial_low_q[15] ,
  input  [  0:0] \__pi_partial_low_q[16] ,
  input  [  0:0] \__pi_partial_low_q[17] ,
  input  [  0:0] \__pi_partial_low_q[18] ,
  input  [  0:0] \__pi_partial_low_q[19] ,
  input  [  0:0] \__pi_partial_low_q[1] ,
  input  [  0:0] \__pi_partial_low_q[20] ,
  input  [  0:0] \__pi_partial_low_q[21] ,
  input  [  0:0] \__pi_partial_low_q[22] ,
  input  [  0:0] \__pi_partial_low_q[23] ,
  input  [  0:0] \__pi_partial_low_q[2] ,
  input  [  0:0] \__pi_partial_low_q[3] ,
  input  [  0:0] \__pi_partial_low_q[4] ,
  input  [  0:0] \__pi_partial_low_q[5] ,
  input  [  0:0] \__pi_partial_low_q[6] ,
  input  [  0:0] \__pi_partial_low_q[7] ,
  input  [  0:0] \__pi_partial_low_q[8] ,
  input  [  0:0] \__pi_partial_low_q[9] ,
  input  [  0:0] \__pi_partial_valid_q ,
  input  [  0:0] \__pi_product[0] ,
  input  [  0:0] \__pi_product[10] ,
  input  [  0:0] \__pi_product[11] ,
  input  [  0:0] \__pi_product[12] ,
  input  [  0:0] \__pi_product[13] ,
  input  [  0:0] \__pi_product[14] ,
  input  [  0:0] \__pi_product[15] ,
  input  [  0:0] \__pi_product[16] ,
  input  [  0:0] \__pi_product[17] ,
  input  [  0:0] \__pi_product[18] ,
  input  [  0:0] \__pi_product[19] ,
  input  [  0:0] \__pi_product[1] ,
  input  [  0:0] \__pi_product[20] ,
  input  [  0:0] \__pi_product[21] ,
  input  [  0:0] \__pi_product[23] ,
  input  [  0:0] \__pi_product[24] ,
  input  [  0:0] \__pi_product[25] ,
  input  [  0:0] \__pi_product[26] ,
  input  [  0:0] \__pi_product[27] ,
  input  [  0:0] \__pi_product[28] ,
  input  [  0:0] \__pi_product[29] ,
  input  [  0:0] \__pi_product[2] ,
  input  [  0:0] \__pi_product[30] ,
  input  [  0:0] \__pi_product[31] ,
  input  [  0:0] \__pi_product[3] ,
  input  [  0:0] \__pi_product[4] ,
  input  [  0:0] \__pi_product[5] ,
  input  [  0:0] \__pi_product[6] ,
  input  [  0:0] \__pi_product[7] ,
  input  [  0:0] \__pi_product[8] ,
  input  [  0:0] \__pi_product[9] ,
  input  [  0:0] \__pi_rst_n ,
`ifdef DIRECT_CROSS_POINTS
`else
`endif
  output [  0:0] \__po_product[22]__gold ,
  output [  0:0] \__po_product[22]__gate
);
  \gold.pipelined_multiplier.product.22 gold (
    .\__pi_a_extended[0] (\__pi_a_extended[0] ),
    .\__pi_a_extended[10] (\__pi_a_extended[10] ),
    .\__pi_a_extended[11] (\__pi_a_extended[11] ),
    .\__pi_a_extended[12] (\__pi_a_extended[12] ),
    .\__pi_a_extended[13] (\__pi_a_extended[13] ),
    .\__pi_a_extended[14] (\__pi_a_extended[14] ),
    .\__pi_a_extended[15] (\__pi_a_extended[15] ),
    .\__pi_a_extended[1] (\__pi_a_extended[1] ),
    .\__pi_a_extended[2] (\__pi_a_extended[2] ),
    .\__pi_a_extended[3] (\__pi_a_extended[3] ),
    .\__pi_a_extended[4] (\__pi_a_extended[4] ),
    .\__pi_a_extended[5] (\__pi_a_extended[5] ),
    .\__pi_a_extended[6] (\__pi_a_extended[6] ),
    .\__pi_a_extended[7] (\__pi_a_extended[7] ),
    .\__pi_a_extended[8] (\__pi_a_extended[8] ),
    .\__pi_a_extended[9] (\__pi_a_extended[9] ),
    .\__pi_b_low_extended[0] (\__pi_b_low_extended[0] ),
    .\__pi_b_low_extended[1] (\__pi_b_low_extended[1] ),
    .\__pi_b_low_extended[2] (\__pi_b_low_extended[2] ),
    .\__pi_b_low_extended[3] (\__pi_b_low_extended[3] ),
    .\__pi_b_low_extended[4] (\__pi_b_low_extended[4] ),
    .\__pi_b_low_extended[5] (\__pi_b_low_extended[5] ),
    .\__pi_b_low_extended[6] (\__pi_b_low_extended[6] ),
    .\__pi_b_low_extended[7] (\__pi_b_low_extended[7] ),
    .\__pi_clk (\__pi_clk ),
    .\__pi_in_valid (\__pi_in_valid ),
    .\__pi_partial_high_q[0] (\__pi_partial_high_q[0] ),
    .\__pi_partial_high_q[10] (\__pi_partial_high_q[10] ),
    .\__pi_partial_high_q[11] (\__pi_partial_high_q[11] ),
    .\__pi_partial_high_q[12] (\__pi_partial_high_q[12] ),
    .\__pi_partial_high_q[13] (\__pi_partial_high_q[13] ),
    .\__pi_partial_high_q[14] (\__pi_partial_high_q[14] ),
    .\__pi_partial_high_q[15] (\__pi_partial_high_q[15] ),
    .\__pi_partial_high_q[16] (\__pi_partial_high_q[16] ),
    .\__pi_partial_high_q[17] (\__pi_partial_high_q[17] ),
    .\__pi_partial_high_q[18] (\__pi_partial_high_q[18] ),
    .\__pi_partial_high_q[19] (\__pi_partial_high_q[19] ),
    .\__pi_partial_high_q[1] (\__pi_partial_high_q[1] ),
    .\__pi_partial_high_q[20] (\__pi_partial_high_q[20] ),
    .\__pi_partial_high_q[21] (\__pi_partial_high_q[21] ),
    .\__pi_partial_high_q[22] (\__pi_partial_high_q[22] ),
    .\__pi_partial_high_q[23] (\__pi_partial_high_q[23] ),
    .\__pi_partial_high_q[2] (\__pi_partial_high_q[2] ),
    .\__pi_partial_high_q[3] (\__pi_partial_high_q[3] ),
    .\__pi_partial_high_q[4] (\__pi_partial_high_q[4] ),
    .\__pi_partial_high_q[5] (\__pi_partial_high_q[5] ),
    .\__pi_partial_high_q[6] (\__pi_partial_high_q[6] ),
    .\__pi_partial_high_q[7] (\__pi_partial_high_q[7] ),
    .\__pi_partial_high_q[8] (\__pi_partial_high_q[8] ),
    .\__pi_partial_high_q[9] (\__pi_partial_high_q[9] ),
    .\__pi_partial_low_q[0] (\__pi_partial_low_q[0] ),
    .\__pi_partial_low_q[10] (\__pi_partial_low_q[10] ),
    .\__pi_partial_low_q[11] (\__pi_partial_low_q[11] ),
    .\__pi_partial_low_q[12] (\__pi_partial_low_q[12] ),
    .\__pi_partial_low_q[13] (\__pi_partial_low_q[13] ),
    .\__pi_partial_low_q[14] (\__pi_partial_low_q[14] ),
    .\__pi_partial_low_q[15] (\__pi_partial_low_q[15] ),
    .\__pi_partial_low_q[16] (\__pi_partial_low_q[16] ),
    .\__pi_partial_low_q[17] (\__pi_partial_low_q[17] ),
    .\__pi_partial_low_q[18] (\__pi_partial_low_q[18] ),
    .\__pi_partial_low_q[19] (\__pi_partial_low_q[19] ),
    .\__pi_partial_low_q[1] (\__pi_partial_low_q[1] ),
    .\__pi_partial_low_q[20] (\__pi_partial_low_q[20] ),
    .\__pi_partial_low_q[21] (\__pi_partial_low_q[21] ),
    .\__pi_partial_low_q[22] (\__pi_partial_low_q[22] ),
    .\__pi_partial_low_q[23] (\__pi_partial_low_q[23] ),
    .\__pi_partial_low_q[2] (\__pi_partial_low_q[2] ),
    .\__pi_partial_low_q[3] (\__pi_partial_low_q[3] ),
    .\__pi_partial_low_q[4] (\__pi_partial_low_q[4] ),
    .\__pi_partial_low_q[5] (\__pi_partial_low_q[5] ),
    .\__pi_partial_low_q[6] (\__pi_partial_low_q[6] ),
    .\__pi_partial_low_q[7] (\__pi_partial_low_q[7] ),
    .\__pi_partial_low_q[8] (\__pi_partial_low_q[8] ),
    .\__pi_partial_low_q[9] (\__pi_partial_low_q[9] ),
    .\__pi_partial_valid_q (\__pi_partial_valid_q ),
    .\__pi_product[0] (\__pi_product[0] ),
    .\__pi_product[10] (\__pi_product[10] ),
    .\__pi_product[11] (\__pi_product[11] ),
    .\__pi_product[12] (\__pi_product[12] ),
    .\__pi_product[13] (\__pi_product[13] ),
    .\__pi_product[14] (\__pi_product[14] ),
    .\__pi_product[15] (\__pi_product[15] ),
    .\__pi_product[16] (\__pi_product[16] ),
    .\__pi_product[17] (\__pi_product[17] ),
    .\__pi_product[18] (\__pi_product[18] ),
    .\__pi_product[19] (\__pi_product[19] ),
    .\__pi_product[1] (\__pi_product[1] ),
    .\__pi_product[20] (\__pi_product[20] ),
    .\__pi_product[21] (\__pi_product[21] ),
    .\__pi_product[23] (\__pi_product[23] ),
    .\__pi_product[24] (\__pi_product[24] ),
    .\__pi_product[25] (\__pi_product[25] ),
    .\__pi_product[26] (\__pi_product[26] ),
    .\__pi_product[27] (\__pi_product[27] ),
    .\__pi_product[28] (\__pi_product[28] ),
    .\__pi_product[29] (\__pi_product[29] ),
    .\__pi_product[2] (\__pi_product[2] ),
    .\__pi_product[30] (\__pi_product[30] ),
    .\__pi_product[31] (\__pi_product[31] ),
    .\__pi_product[3] (\__pi_product[3] ),
    .\__pi_product[4] (\__pi_product[4] ),
    .\__pi_product[5] (\__pi_product[5] ),
    .\__pi_product[6] (\__pi_product[6] ),
    .\__pi_product[7] (\__pi_product[7] ),
    .\__pi_product[8] (\__pi_product[8] ),
    .\__pi_product[9] (\__pi_product[9] ),
    .\__pi_rst_n (\__pi_rst_n ),
`ifdef DIRECT_CROSS_POINTS
`else
`endif
    .\__po_product[22] (\__po_product[22]__gold )
  );
  \gate.pipelined_multiplier.product.22 gate (
    .\__pi_a_extended[0] (\__pi_a_extended[0] ),
    .\__pi_a_extended[10] (\__pi_a_extended[10] ),
    .\__pi_a_extended[11] (\__pi_a_extended[11] ),
    .\__pi_a_extended[12] (\__pi_a_extended[12] ),
    .\__pi_a_extended[13] (\__pi_a_extended[13] ),
    .\__pi_a_extended[14] (\__pi_a_extended[14] ),
    .\__pi_a_extended[15] (\__pi_a_extended[15] ),
    .\__pi_a_extended[1] (\__pi_a_extended[1] ),
    .\__pi_a_extended[2] (\__pi_a_extended[2] ),
    .\__pi_a_extended[3] (\__pi_a_extended[3] ),
    .\__pi_a_extended[4] (\__pi_a_extended[4] ),
    .\__pi_a_extended[5] (\__pi_a_extended[5] ),
    .\__pi_a_extended[6] (\__pi_a_extended[6] ),
    .\__pi_a_extended[7] (\__pi_a_extended[7] ),
    .\__pi_a_extended[8] (\__pi_a_extended[8] ),
    .\__pi_a_extended[9] (\__pi_a_extended[9] ),
    .\__pi_b_low_extended[0] (\__pi_b_low_extended[0] ),
    .\__pi_b_low_extended[1] (\__pi_b_low_extended[1] ),
    .\__pi_b_low_extended[2] (\__pi_b_low_extended[2] ),
    .\__pi_b_low_extended[3] (\__pi_b_low_extended[3] ),
    .\__pi_b_low_extended[4] (\__pi_b_low_extended[4] ),
    .\__pi_b_low_extended[5] (\__pi_b_low_extended[5] ),
    .\__pi_b_low_extended[6] (\__pi_b_low_extended[6] ),
    .\__pi_b_low_extended[7] (\__pi_b_low_extended[7] ),
    .\__pi_clk (\__pi_clk ),
    .\__pi_in_valid (\__pi_in_valid ),
    .\__pi_partial_high_q[0] (\__pi_partial_high_q[0] ),
    .\__pi_partial_high_q[10] (\__pi_partial_high_q[10] ),
    .\__pi_partial_high_q[11] (\__pi_partial_high_q[11] ),
    .\__pi_partial_high_q[12] (\__pi_partial_high_q[12] ),
    .\__pi_partial_high_q[13] (\__pi_partial_high_q[13] ),
    .\__pi_partial_high_q[14] (\__pi_partial_high_q[14] ),
    .\__pi_partial_high_q[15] (\__pi_partial_high_q[15] ),
    .\__pi_partial_high_q[16] (\__pi_partial_high_q[16] ),
    .\__pi_partial_high_q[17] (\__pi_partial_high_q[17] ),
    .\__pi_partial_high_q[18] (\__pi_partial_high_q[18] ),
    .\__pi_partial_high_q[19] (\__pi_partial_high_q[19] ),
    .\__pi_partial_high_q[1] (\__pi_partial_high_q[1] ),
    .\__pi_partial_high_q[20] (\__pi_partial_high_q[20] ),
    .\__pi_partial_high_q[21] (\__pi_partial_high_q[21] ),
    .\__pi_partial_high_q[22] (\__pi_partial_high_q[22] ),
    .\__pi_partial_high_q[23] (\__pi_partial_high_q[23] ),
    .\__pi_partial_high_q[2] (\__pi_partial_high_q[2] ),
    .\__pi_partial_high_q[3] (\__pi_partial_high_q[3] ),
    .\__pi_partial_high_q[4] (\__pi_partial_high_q[4] ),
    .\__pi_partial_high_q[5] (\__pi_partial_high_q[5] ),
    .\__pi_partial_high_q[6] (\__pi_partial_high_q[6] ),
    .\__pi_partial_high_q[7] (\__pi_partial_high_q[7] ),
    .\__pi_partial_high_q[8] (\__pi_partial_high_q[8] ),
    .\__pi_partial_high_q[9] (\__pi_partial_high_q[9] ),
    .\__pi_partial_low_q[0] (\__pi_partial_low_q[0] ),
    .\__pi_partial_low_q[10] (\__pi_partial_low_q[10] ),
    .\__pi_partial_low_q[11] (\__pi_partial_low_q[11] ),
    .\__pi_partial_low_q[12] (\__pi_partial_low_q[12] ),
    .\__pi_partial_low_q[13] (\__pi_partial_low_q[13] ),
    .\__pi_partial_low_q[14] (\__pi_partial_low_q[14] ),
    .\__pi_partial_low_q[15] (\__pi_partial_low_q[15] ),
    .\__pi_partial_low_q[16] (\__pi_partial_low_q[16] ),
    .\__pi_partial_low_q[17] (\__pi_partial_low_q[17] ),
    .\__pi_partial_low_q[18] (\__pi_partial_low_q[18] ),
    .\__pi_partial_low_q[19] (\__pi_partial_low_q[19] ),
    .\__pi_partial_low_q[1] (\__pi_partial_low_q[1] ),
    .\__pi_partial_low_q[20] (\__pi_partial_low_q[20] ),
    .\__pi_partial_low_q[21] (\__pi_partial_low_q[21] ),
    .\__pi_partial_low_q[22] (\__pi_partial_low_q[22] ),
    .\__pi_partial_low_q[23] (\__pi_partial_low_q[23] ),
    .\__pi_partial_low_q[2] (\__pi_partial_low_q[2] ),
    .\__pi_partial_low_q[3] (\__pi_partial_low_q[3] ),
    .\__pi_partial_low_q[4] (\__pi_partial_low_q[4] ),
    .\__pi_partial_low_q[5] (\__pi_partial_low_q[5] ),
    .\__pi_partial_low_q[6] (\__pi_partial_low_q[6] ),
    .\__pi_partial_low_q[7] (\__pi_partial_low_q[7] ),
    .\__pi_partial_low_q[8] (\__pi_partial_low_q[8] ),
    .\__pi_partial_low_q[9] (\__pi_partial_low_q[9] ),
    .\__pi_partial_valid_q (\__pi_partial_valid_q ),
    .\__pi_product[0] (\__pi_product[0] ),
    .\__pi_product[10] (\__pi_product[10] ),
    .\__pi_product[11] (\__pi_product[11] ),
    .\__pi_product[12] (\__pi_product[12] ),
    .\__pi_product[13] (\__pi_product[13] ),
    .\__pi_product[14] (\__pi_product[14] ),
    .\__pi_product[15] (\__pi_product[15] ),
    .\__pi_product[16] (\__pi_product[16] ),
    .\__pi_product[17] (\__pi_product[17] ),
    .\__pi_product[18] (\__pi_product[18] ),
    .\__pi_product[19] (\__pi_product[19] ),
    .\__pi_product[1] (\__pi_product[1] ),
    .\__pi_product[20] (\__pi_product[20] ),
    .\__pi_product[21] (\__pi_product[21] ),
    .\__pi_product[23] (\__pi_product[23] ),
    .\__pi_product[24] (\__pi_product[24] ),
    .\__pi_product[25] (\__pi_product[25] ),
    .\__pi_product[26] (\__pi_product[26] ),
    .\__pi_product[27] (\__pi_product[27] ),
    .\__pi_product[28] (\__pi_product[28] ),
    .\__pi_product[29] (\__pi_product[29] ),
    .\__pi_product[2] (\__pi_product[2] ),
    .\__pi_product[30] (\__pi_product[30] ),
    .\__pi_product[31] (\__pi_product[31] ),
    .\__pi_product[3] (\__pi_product[3] ),
    .\__pi_product[4] (\__pi_product[4] ),
    .\__pi_product[5] (\__pi_product[5] ),
    .\__pi_product[6] (\__pi_product[6] ),
    .\__pi_product[7] (\__pi_product[7] ),
    .\__pi_product[8] (\__pi_product[8] ),
    .\__pi_product[9] (\__pi_product[9] ),
    .\__pi_rst_n (\__pi_rst_n ),
`ifdef DIRECT_CROSS_POINTS
`else
`endif
    .\__po_product[22] (\__po_product[22]__gate )
  );
`ifdef ASSUME_DEFINED_INPUTS
  miter_def_prop #(1, "assume") \__pi_a_extended[0]__assume (\__pi_a_extended[0] );
  miter_def_prop #(1, "assume") \__pi_a_extended[10]__assume (\__pi_a_extended[10] );
  miter_def_prop #(1, "assume") \__pi_a_extended[11]__assume (\__pi_a_extended[11] );
  miter_def_prop #(1, "assume") \__pi_a_extended[12]__assume (\__pi_a_extended[12] );
  miter_def_prop #(1, "assume") \__pi_a_extended[13]__assume (\__pi_a_extended[13] );
  miter_def_prop #(1, "assume") \__pi_a_extended[14]__assume (\__pi_a_extended[14] );
  miter_def_prop #(1, "assume") \__pi_a_extended[15]__assume (\__pi_a_extended[15] );
  miter_def_prop #(1, "assume") \__pi_a_extended[1]__assume (\__pi_a_extended[1] );
  miter_def_prop #(1, "assume") \__pi_a_extended[2]__assume (\__pi_a_extended[2] );
  miter_def_prop #(1, "assume") \__pi_a_extended[3]__assume (\__pi_a_extended[3] );
  miter_def_prop #(1, "assume") \__pi_a_extended[4]__assume (\__pi_a_extended[4] );
  miter_def_prop #(1, "assume") \__pi_a_extended[5]__assume (\__pi_a_extended[5] );
  miter_def_prop #(1, "assume") \__pi_a_extended[6]__assume (\__pi_a_extended[6] );
  miter_def_prop #(1, "assume") \__pi_a_extended[7]__assume (\__pi_a_extended[7] );
  miter_def_prop #(1, "assume") \__pi_a_extended[8]__assume (\__pi_a_extended[8] );
  miter_def_prop #(1, "assume") \__pi_a_extended[9]__assume (\__pi_a_extended[9] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[0]__assume (\__pi_b_low_extended[0] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[1]__assume (\__pi_b_low_extended[1] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[2]__assume (\__pi_b_low_extended[2] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[3]__assume (\__pi_b_low_extended[3] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[4]__assume (\__pi_b_low_extended[4] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[5]__assume (\__pi_b_low_extended[5] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[6]__assume (\__pi_b_low_extended[6] );
  miter_def_prop #(1, "assume") \__pi_b_low_extended[7]__assume (\__pi_b_low_extended[7] );
  miter_def_prop #(1, "assume") \__pi_clk__assume (\__pi_clk );
  miter_def_prop #(1, "assume") \__pi_in_valid__assume (\__pi_in_valid );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[0]__assume (\__pi_partial_high_q[0] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[10]__assume (\__pi_partial_high_q[10] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[11]__assume (\__pi_partial_high_q[11] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[12]__assume (\__pi_partial_high_q[12] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[13]__assume (\__pi_partial_high_q[13] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[14]__assume (\__pi_partial_high_q[14] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[15]__assume (\__pi_partial_high_q[15] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[16]__assume (\__pi_partial_high_q[16] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[17]__assume (\__pi_partial_high_q[17] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[18]__assume (\__pi_partial_high_q[18] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[19]__assume (\__pi_partial_high_q[19] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[1]__assume (\__pi_partial_high_q[1] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[20]__assume (\__pi_partial_high_q[20] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[21]__assume (\__pi_partial_high_q[21] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[22]__assume (\__pi_partial_high_q[22] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[23]__assume (\__pi_partial_high_q[23] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[2]__assume (\__pi_partial_high_q[2] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[3]__assume (\__pi_partial_high_q[3] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[4]__assume (\__pi_partial_high_q[4] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[5]__assume (\__pi_partial_high_q[5] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[6]__assume (\__pi_partial_high_q[6] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[7]__assume (\__pi_partial_high_q[7] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[8]__assume (\__pi_partial_high_q[8] );
  miter_def_prop #(1, "assume") \__pi_partial_high_q[9]__assume (\__pi_partial_high_q[9] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[0]__assume (\__pi_partial_low_q[0] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[10]__assume (\__pi_partial_low_q[10] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[11]__assume (\__pi_partial_low_q[11] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[12]__assume (\__pi_partial_low_q[12] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[13]__assume (\__pi_partial_low_q[13] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[14]__assume (\__pi_partial_low_q[14] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[15]__assume (\__pi_partial_low_q[15] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[16]__assume (\__pi_partial_low_q[16] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[17]__assume (\__pi_partial_low_q[17] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[18]__assume (\__pi_partial_low_q[18] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[19]__assume (\__pi_partial_low_q[19] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[1]__assume (\__pi_partial_low_q[1] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[20]__assume (\__pi_partial_low_q[20] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[21]__assume (\__pi_partial_low_q[21] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[22]__assume (\__pi_partial_low_q[22] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[23]__assume (\__pi_partial_low_q[23] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[2]__assume (\__pi_partial_low_q[2] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[3]__assume (\__pi_partial_low_q[3] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[4]__assume (\__pi_partial_low_q[4] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[5]__assume (\__pi_partial_low_q[5] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[6]__assume (\__pi_partial_low_q[6] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[7]__assume (\__pi_partial_low_q[7] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[8]__assume (\__pi_partial_low_q[8] );
  miter_def_prop #(1, "assume") \__pi_partial_low_q[9]__assume (\__pi_partial_low_q[9] );
  miter_def_prop #(1, "assume") \__pi_partial_valid_q__assume (\__pi_partial_valid_q );
  miter_def_prop #(1, "assume") \__pi_product[0]__assume (\__pi_product[0] );
  miter_def_prop #(1, "assume") \__pi_product[10]__assume (\__pi_product[10] );
  miter_def_prop #(1, "assume") \__pi_product[11]__assume (\__pi_product[11] );
  miter_def_prop #(1, "assume") \__pi_product[12]__assume (\__pi_product[12] );
  miter_def_prop #(1, "assume") \__pi_product[13]__assume (\__pi_product[13] );
  miter_def_prop #(1, "assume") \__pi_product[14]__assume (\__pi_product[14] );
  miter_def_prop #(1, "assume") \__pi_product[15]__assume (\__pi_product[15] );
  miter_def_prop #(1, "assume") \__pi_product[16]__assume (\__pi_product[16] );
  miter_def_prop #(1, "assume") \__pi_product[17]__assume (\__pi_product[17] );
  miter_def_prop #(1, "assume") \__pi_product[18]__assume (\__pi_product[18] );
  miter_def_prop #(1, "assume") \__pi_product[19]__assume (\__pi_product[19] );
  miter_def_prop #(1, "assume") \__pi_product[1]__assume (\__pi_product[1] );
  miter_def_prop #(1, "assume") \__pi_product[20]__assume (\__pi_product[20] );
  miter_def_prop #(1, "assume") \__pi_product[21]__assume (\__pi_product[21] );
  miter_def_prop #(1, "assume") \__pi_product[23]__assume (\__pi_product[23] );
  miter_def_prop #(1, "assume") \__pi_product[24]__assume (\__pi_product[24] );
  miter_def_prop #(1, "assume") \__pi_product[25]__assume (\__pi_product[25] );
  miter_def_prop #(1, "assume") \__pi_product[26]__assume (\__pi_product[26] );
  miter_def_prop #(1, "assume") \__pi_product[27]__assume (\__pi_product[27] );
  miter_def_prop #(1, "assume") \__pi_product[28]__assume (\__pi_product[28] );
  miter_def_prop #(1, "assume") \__pi_product[29]__assume (\__pi_product[29] );
  miter_def_prop #(1, "assume") \__pi_product[2]__assume (\__pi_product[2] );
  miter_def_prop #(1, "assume") \__pi_product[30]__assume (\__pi_product[30] );
  miter_def_prop #(1, "assume") \__pi_product[31]__assume (\__pi_product[31] );
  miter_def_prop #(1, "assume") \__pi_product[3]__assume (\__pi_product[3] );
  miter_def_prop #(1, "assume") \__pi_product[4]__assume (\__pi_product[4] );
  miter_def_prop #(1, "assume") \__pi_product[5]__assume (\__pi_product[5] );
  miter_def_prop #(1, "assume") \__pi_product[6]__assume (\__pi_product[6] );
  miter_def_prop #(1, "assume") \__pi_product[7]__assume (\__pi_product[7] );
  miter_def_prop #(1, "assume") \__pi_product[8]__assume (\__pi_product[8] );
  miter_def_prop #(1, "assume") \__pi_product[9]__assume (\__pi_product[9] );
  miter_def_prop #(1, "assume") \__pi_rst_n__assume (\__pi_rst_n );
`endif
`ifndef DIRECT_CROSS_POINTS
`endif
`ifdef CHECK_MATCH_POINTS
`endif
`ifdef CHECK_OUTPUTS
  miter_cmp_prop #(1, "assert") \__po_product[22]__assert (\__po_product[22]__gold , \__po_product[22]__gate );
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
  miter_def_prop #(1, "cover") \__po_product[22]__gold_cover (\__po_product[22]__gold );
`endif
`ifdef COVER_DEF_GATE_OUTPUTS
  miter_def_prop #(1, "cover") \__po_product[22]__gate_cover (\__po_product[22]__gate );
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
module \gold.pipelined_multiplier.product.22 (
  input  [  0:0] \__pi_a_extended[0] ,
  input  [  0:0] \__pi_a_extended[10] ,
  input  [  0:0] \__pi_a_extended[11] ,
  input  [  0:0] \__pi_a_extended[12] ,
  input  [  0:0] \__pi_a_extended[13] ,
  input  [  0:0] \__pi_a_extended[14] ,
  input  [  0:0] \__pi_a_extended[15] ,
  input  [  0:0] \__pi_a_extended[1] ,
  input  [  0:0] \__pi_a_extended[2] ,
  input  [  0:0] \__pi_a_extended[3] ,
  input  [  0:0] \__pi_a_extended[4] ,
  input  [  0:0] \__pi_a_extended[5] ,
  input  [  0:0] \__pi_a_extended[6] ,
  input  [  0:0] \__pi_a_extended[7] ,
  input  [  0:0] \__pi_a_extended[8] ,
  input  [  0:0] \__pi_a_extended[9] ,
  input  [  0:0] \__pi_b_low_extended[0] ,
  input  [  0:0] \__pi_b_low_extended[1] ,
  input  [  0:0] \__pi_b_low_extended[2] ,
  input  [  0:0] \__pi_b_low_extended[3] ,
  input  [  0:0] \__pi_b_low_extended[4] ,
  input  [  0:0] \__pi_b_low_extended[5] ,
  input  [  0:0] \__pi_b_low_extended[6] ,
  input  [  0:0] \__pi_b_low_extended[7] ,
  input  [  0:0] \__pi_clk ,
  input  [  0:0] \__pi_in_valid ,
  input  [  0:0] \__pi_partial_high_q[0] ,
  input  [  0:0] \__pi_partial_high_q[10] ,
  input  [  0:0] \__pi_partial_high_q[11] ,
  input  [  0:0] \__pi_partial_high_q[12] ,
  input  [  0:0] \__pi_partial_high_q[13] ,
  input  [  0:0] \__pi_partial_high_q[14] ,
  input  [  0:0] \__pi_partial_high_q[15] ,
  input  [  0:0] \__pi_partial_high_q[16] ,
  input  [  0:0] \__pi_partial_high_q[17] ,
  input  [  0:0] \__pi_partial_high_q[18] ,
  input  [  0:0] \__pi_partial_high_q[19] ,
  input  [  0:0] \__pi_partial_high_q[1] ,
  input  [  0:0] \__pi_partial_high_q[20] ,
  input  [  0:0] \__pi_partial_high_q[21] ,
  input  [  0:0] \__pi_partial_high_q[22] ,
  input  [  0:0] \__pi_partial_high_q[23] ,
  input  [  0:0] \__pi_partial_high_q[2] ,
  input  [  0:0] \__pi_partial_high_q[3] ,
  input  [  0:0] \__pi_partial_high_q[4] ,
  input  [  0:0] \__pi_partial_high_q[5] ,
  input  [  0:0] \__pi_partial_high_q[6] ,
  input  [  0:0] \__pi_partial_high_q[7] ,
  input  [  0:0] \__pi_partial_high_q[8] ,
  input  [  0:0] \__pi_partial_high_q[9] ,
  input  [  0:0] \__pi_partial_low_q[0] ,
  input  [  0:0] \__pi_partial_low_q[10] ,
  input  [  0:0] \__pi_partial_low_q[11] ,
  input  [  0:0] \__pi_partial_low_q[12] ,
  input  [  0:0] \__pi_partial_low_q[13] ,
  input  [  0:0] \__pi_partial_low_q[14] ,
  input  [  0:0] \__pi_partial_low_q[15] ,
  input  [  0:0] \__pi_partial_low_q[16] ,
  input  [  0:0] \__pi_partial_low_q[17] ,
  input  [  0:0] \__pi_partial_low_q[18] ,
  input  [  0:0] \__pi_partial_low_q[19] ,
  input  [  0:0] \__pi_partial_low_q[1] ,
  input  [  0:0] \__pi_partial_low_q[20] ,
  input  [  0:0] \__pi_partial_low_q[21] ,
  input  [  0:0] \__pi_partial_low_q[22] ,
  input  [  0:0] \__pi_partial_low_q[23] ,
  input  [  0:0] \__pi_partial_low_q[2] ,
  input  [  0:0] \__pi_partial_low_q[3] ,
  input  [  0:0] \__pi_partial_low_q[4] ,
  input  [  0:0] \__pi_partial_low_q[5] ,
  input  [  0:0] \__pi_partial_low_q[6] ,
  input  [  0:0] \__pi_partial_low_q[7] ,
  input  [  0:0] \__pi_partial_low_q[8] ,
  input  [  0:0] \__pi_partial_low_q[9] ,
  input  [  0:0] \__pi_partial_valid_q ,
  input  [  0:0] \__pi_product[0] ,
  input  [  0:0] \__pi_product[10] ,
  input  [  0:0] \__pi_product[11] ,
  input  [  0:0] \__pi_product[12] ,
  input  [  0:0] \__pi_product[13] ,
  input  [  0:0] \__pi_product[14] ,
  input  [  0:0] \__pi_product[15] ,
  input  [  0:0] \__pi_product[16] ,
  input  [  0:0] \__pi_product[17] ,
  input  [  0:0] \__pi_product[18] ,
  input  [  0:0] \__pi_product[19] ,
  input  [  0:0] \__pi_product[1] ,
  input  [  0:0] \__pi_product[20] ,
  input  [  0:0] \__pi_product[21] ,
  input  [  0:0] \__pi_product[23] ,
  input  [  0:0] \__pi_product[24] ,
  input  [  0:0] \__pi_product[25] ,
  input  [  0:0] \__pi_product[26] ,
  input  [  0:0] \__pi_product[27] ,
  input  [  0:0] \__pi_product[28] ,
  input  [  0:0] \__pi_product[29] ,
  input  [  0:0] \__pi_product[2] ,
  input  [  0:0] \__pi_product[30] ,
  input  [  0:0] \__pi_product[31] ,
  input  [  0:0] \__pi_product[3] ,
  input  [  0:0] \__pi_product[4] ,
  input  [  0:0] \__pi_product[5] ,
  input  [  0:0] \__pi_product[6] ,
  input  [  0:0] \__pi_product[7] ,
  input  [  0:0] \__pi_product[8] ,
  input  [  0:0] \__pi_product[9] ,
  input  [  0:0] \__pi_rst_n ,
  output [  0:0] \__po_product[22]
);
endmodule
module \gate.pipelined_multiplier.product.22 (
  input  [  0:0] \__pi_a_extended[0] ,
  input  [  0:0] \__pi_a_extended[10] ,
  input  [  0:0] \__pi_a_extended[11] ,
  input  [  0:0] \__pi_a_extended[12] ,
  input  [  0:0] \__pi_a_extended[13] ,
  input  [  0:0] \__pi_a_extended[14] ,
  input  [  0:0] \__pi_a_extended[15] ,
  input  [  0:0] \__pi_a_extended[1] ,
  input  [  0:0] \__pi_a_extended[2] ,
  input  [  0:0] \__pi_a_extended[3] ,
  input  [  0:0] \__pi_a_extended[4] ,
  input  [  0:0] \__pi_a_extended[5] ,
  input  [  0:0] \__pi_a_extended[6] ,
  input  [  0:0] \__pi_a_extended[7] ,
  input  [  0:0] \__pi_a_extended[8] ,
  input  [  0:0] \__pi_a_extended[9] ,
  input  [  0:0] \__pi_b_low_extended[0] ,
  input  [  0:0] \__pi_b_low_extended[1] ,
  input  [  0:0] \__pi_b_low_extended[2] ,
  input  [  0:0] \__pi_b_low_extended[3] ,
  input  [  0:0] \__pi_b_low_extended[4] ,
  input  [  0:0] \__pi_b_low_extended[5] ,
  input  [  0:0] \__pi_b_low_extended[6] ,
  input  [  0:0] \__pi_b_low_extended[7] ,
  input  [  0:0] \__pi_clk ,
  input  [  0:0] \__pi_in_valid ,
  input  [  0:0] \__pi_partial_high_q[0] ,
  input  [  0:0] \__pi_partial_high_q[10] ,
  input  [  0:0] \__pi_partial_high_q[11] ,
  input  [  0:0] \__pi_partial_high_q[12] ,
  input  [  0:0] \__pi_partial_high_q[13] ,
  input  [  0:0] \__pi_partial_high_q[14] ,
  input  [  0:0] \__pi_partial_high_q[15] ,
  input  [  0:0] \__pi_partial_high_q[16] ,
  input  [  0:0] \__pi_partial_high_q[17] ,
  input  [  0:0] \__pi_partial_high_q[18] ,
  input  [  0:0] \__pi_partial_high_q[19] ,
  input  [  0:0] \__pi_partial_high_q[1] ,
  input  [  0:0] \__pi_partial_high_q[20] ,
  input  [  0:0] \__pi_partial_high_q[21] ,
  input  [  0:0] \__pi_partial_high_q[22] ,
  input  [  0:0] \__pi_partial_high_q[23] ,
  input  [  0:0] \__pi_partial_high_q[2] ,
  input  [  0:0] \__pi_partial_high_q[3] ,
  input  [  0:0] \__pi_partial_high_q[4] ,
  input  [  0:0] \__pi_partial_high_q[5] ,
  input  [  0:0] \__pi_partial_high_q[6] ,
  input  [  0:0] \__pi_partial_high_q[7] ,
  input  [  0:0] \__pi_partial_high_q[8] ,
  input  [  0:0] \__pi_partial_high_q[9] ,
  input  [  0:0] \__pi_partial_low_q[0] ,
  input  [  0:0] \__pi_partial_low_q[10] ,
  input  [  0:0] \__pi_partial_low_q[11] ,
  input  [  0:0] \__pi_partial_low_q[12] ,
  input  [  0:0] \__pi_partial_low_q[13] ,
  input  [  0:0] \__pi_partial_low_q[14] ,
  input  [  0:0] \__pi_partial_low_q[15] ,
  input  [  0:0] \__pi_partial_low_q[16] ,
  input  [  0:0] \__pi_partial_low_q[17] ,
  input  [  0:0] \__pi_partial_low_q[18] ,
  input  [  0:0] \__pi_partial_low_q[19] ,
  input  [  0:0] \__pi_partial_low_q[1] ,
  input  [  0:0] \__pi_partial_low_q[20] ,
  input  [  0:0] \__pi_partial_low_q[21] ,
  input  [  0:0] \__pi_partial_low_q[22] ,
  input  [  0:0] \__pi_partial_low_q[23] ,
  input  [  0:0] \__pi_partial_low_q[2] ,
  input  [  0:0] \__pi_partial_low_q[3] ,
  input  [  0:0] \__pi_partial_low_q[4] ,
  input  [  0:0] \__pi_partial_low_q[5] ,
  input  [  0:0] \__pi_partial_low_q[6] ,
  input  [  0:0] \__pi_partial_low_q[7] ,
  input  [  0:0] \__pi_partial_low_q[8] ,
  input  [  0:0] \__pi_partial_low_q[9] ,
  input  [  0:0] \__pi_partial_valid_q ,
  input  [  0:0] \__pi_product[0] ,
  input  [  0:0] \__pi_product[10] ,
  input  [  0:0] \__pi_product[11] ,
  input  [  0:0] \__pi_product[12] ,
  input  [  0:0] \__pi_product[13] ,
  input  [  0:0] \__pi_product[14] ,
  input  [  0:0] \__pi_product[15] ,
  input  [  0:0] \__pi_product[16] ,
  input  [  0:0] \__pi_product[17] ,
  input  [  0:0] \__pi_product[18] ,
  input  [  0:0] \__pi_product[19] ,
  input  [  0:0] \__pi_product[1] ,
  input  [  0:0] \__pi_product[20] ,
  input  [  0:0] \__pi_product[21] ,
  input  [  0:0] \__pi_product[23] ,
  input  [  0:0] \__pi_product[24] ,
  input  [  0:0] \__pi_product[25] ,
  input  [  0:0] \__pi_product[26] ,
  input  [  0:0] \__pi_product[27] ,
  input  [  0:0] \__pi_product[28] ,
  input  [  0:0] \__pi_product[29] ,
  input  [  0:0] \__pi_product[2] ,
  input  [  0:0] \__pi_product[30] ,
  input  [  0:0] \__pi_product[31] ,
  input  [  0:0] \__pi_product[3] ,
  input  [  0:0] \__pi_product[4] ,
  input  [  0:0] \__pi_product[5] ,
  input  [  0:0] \__pi_product[6] ,
  input  [  0:0] \__pi_product[7] ,
  input  [  0:0] \__pi_product[8] ,
  input  [  0:0] \__pi_product[9] ,
  input  [  0:0] \__pi_rst_n ,
  output [  0:0] \__po_product[22]
);
endmodule
