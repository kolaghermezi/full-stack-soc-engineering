module miter (
  input  [  0:0] \__pi_a[0] ,
  input  [  0:0] \__pi_a[10] ,
  input  [  0:0] \__pi_a[11] ,
  input  [  0:0] \__pi_a[12] ,
  input  [  0:0] \__pi_a[13] ,
  input  [  0:0] \__pi_a[14] ,
  input  [  0:0] \__pi_a[15] ,
  input  [  0:0] \__pi_a[1] ,
  input  [  0:0] \__pi_a[2] ,
  input  [  0:0] \__pi_a[3] ,
  input  [  0:0] \__pi_a[4] ,
  input  [  0:0] \__pi_a[5] ,
  input  [  0:0] \__pi_a[6] ,
  input  [  0:0] \__pi_a[7] ,
  input  [  0:0] \__pi_a[8] ,
  input  [  0:0] \__pi_a[9] ,
  input  [  0:0] \__pi_b[0] ,
  input  [  0:0] \__pi_b[10] ,
  input  [  0:0] \__pi_b[11] ,
  input  [  0:0] \__pi_b[12] ,
  input  [  0:0] \__pi_b[13] ,
  input  [  0:0] \__pi_b[14] ,
  input  [  0:0] \__pi_b[15] ,
  input  [  0:0] \__pi_b[1] ,
  input  [  0:0] \__pi_b[2] ,
  input  [  0:0] \__pi_b[3] ,
  input  [  0:0] \__pi_b[4] ,
  input  [  0:0] \__pi_b[5] ,
  input  [  0:0] \__pi_b[6] ,
  input  [  0:0] \__pi_b[7] ,
  input  [  0:0] \__pi_b[8] ,
  input  [  0:0] \__pi_b[9] ,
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
  output [  0:0] \__mp_a_extended[16]__gold ,
  output [  0:0] \__mp_a_extended[17]__gold ,
  output [  0:0] \__mp_a_extended[18]__gold ,
  output [  0:0] \__mp_a_extended[19]__gold ,
  output [  0:0] \__mp_a_extended[1]__gold ,
  output [  0:0] \__mp_a_extended[20]__gold ,
  output [  0:0] \__mp_a_extended[21]__gold ,
  output [  0:0] \__mp_a_extended[22]__gold ,
  output [  0:0] \__mp_a_extended[23]__gold ,
  output [  0:0] \__mp_a_extended[24]__gold ,
  output [  0:0] \__mp_a_extended[25]__gold ,
  output [  0:0] \__mp_a_extended[26]__gold ,
  output [  0:0] \__mp_a_extended[27]__gold ,
  output [  0:0] \__mp_a_extended[28]__gold ,
  output [  0:0] \__mp_a_extended[29]__gold ,
  output [  0:0] \__mp_a_extended[2]__gold ,
  output [  0:0] \__mp_a_extended[30]__gold ,
  output [  0:0] \__mp_a_extended[31]__gold ,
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
  output [  0:0] \__mp_b_high_extended[4]__gold ,
  output [  0:0] \__mp_b_high_extended[5]__gold ,
  output [  0:0] \__mp_b_high_extended[6]__gold ,
  output [  0:0] \__mp_b_high_extended[7]__gold ,
  output [  0:0] \__mp_b_low_extended[0]__gold ,
  output [  0:0] \__mp_b_low_extended[1]__gold ,
  output [  0:0] \__mp_b_low_extended[2]__gold ,
  output [  0:0] \__mp_b_low_extended[3]__gold ,
  output [  0:0] \__mp_b_low_extended[4]__gold ,
  output [  0:0] \__mp_b_low_extended[5]__gold ,
  output [  0:0] \__mp_b_low_extended[6]__gold ,
  output [  0:0] \__mp_b_low_extended[7]__gold ,
  output [  0:0] \__mp_partial_high_q[0]__gold ,
  output [  0:0] \__mp_partial_high_q[10]__gold ,
  output [  0:0] \__mp_partial_high_q[11]__gold ,
  output [  0:0] \__mp_partial_high_q[12]__gold ,
  output [  0:0] \__mp_partial_high_q[13]__gold ,
  output [  0:0] \__mp_partial_high_q[14]__gold ,
  output [  0:0] \__mp_partial_high_q[15]__gold ,
  output [  0:0] \__mp_partial_high_q[16]__gold ,
  output [  0:0] \__mp_partial_high_q[17]__gold ,
  output [  0:0] \__mp_partial_high_q[18]__gold ,
  output [  0:0] \__mp_partial_high_q[19]__gold ,
  output [  0:0] \__mp_partial_high_q[1]__gold ,
  output [  0:0] \__mp_partial_high_q[20]__gold ,
  output [  0:0] \__mp_partial_high_q[21]__gold ,
  output [  0:0] \__mp_partial_high_q[22]__gold ,
  output [  0:0] \__mp_partial_high_q[23]__gold ,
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
  output [  0:0] \__mp_partial_low_q[12]__gold ,
  output [  0:0] \__mp_partial_low_q[13]__gold ,
  output [  0:0] \__mp_partial_low_q[14]__gold ,
  output [  0:0] \__mp_partial_low_q[15]__gold ,
  output [  0:0] \__mp_partial_low_q[16]__gold ,
  output [  0:0] \__mp_partial_low_q[17]__gold ,
  output [  0:0] \__mp_partial_low_q[18]__gold ,
  output [  0:0] \__mp_partial_low_q[19]__gold ,
  output [  0:0] \__mp_partial_low_q[1]__gold ,
  output [  0:0] \__mp_partial_low_q[20]__gold ,
  output [  0:0] \__mp_partial_low_q[21]__gold ,
  output [  0:0] \__mp_partial_low_q[22]__gold ,
  output [  0:0] \__mp_partial_low_q[23]__gold ,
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
  output [  0:0] \__mp_a_extended[16]__gate ,
  output [  0:0] \__mp_a_extended[17]__gate ,
  output [  0:0] \__mp_a_extended[18]__gate ,
  output [  0:0] \__mp_a_extended[19]__gate ,
  output [  0:0] \__mp_a_extended[1]__gate ,
  output [  0:0] \__mp_a_extended[20]__gate ,
  output [  0:0] \__mp_a_extended[21]__gate ,
  output [  0:0] \__mp_a_extended[22]__gate ,
  output [  0:0] \__mp_a_extended[23]__gate ,
  output [  0:0] \__mp_a_extended[24]__gate ,
  output [  0:0] \__mp_a_extended[25]__gate ,
  output [  0:0] \__mp_a_extended[26]__gate ,
  output [  0:0] \__mp_a_extended[27]__gate ,
  output [  0:0] \__mp_a_extended[28]__gate ,
  output [  0:0] \__mp_a_extended[29]__gate ,
  output [  0:0] \__mp_a_extended[2]__gate ,
  output [  0:0] \__mp_a_extended[30]__gate ,
  output [  0:0] \__mp_a_extended[31]__gate ,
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
  output [  0:0] \__mp_b_high_extended[4]__gate ,
  output [  0:0] \__mp_b_high_extended[5]__gate ,
  output [  0:0] \__mp_b_high_extended[6]__gate ,
  output [  0:0] \__mp_b_high_extended[7]__gate ,
  output [  0:0] \__mp_b_low_extended[0]__gate ,
  output [  0:0] \__mp_b_low_extended[1]__gate ,
  output [  0:0] \__mp_b_low_extended[2]__gate ,
  output [  0:0] \__mp_b_low_extended[3]__gate ,
  output [  0:0] \__mp_b_low_extended[4]__gate ,
  output [  0:0] \__mp_b_low_extended[5]__gate ,
  output [  0:0] \__mp_b_low_extended[6]__gate ,
  output [  0:0] \__mp_b_low_extended[7]__gate ,
  output [  0:0] \__mp_partial_high_q[0]__gate ,
  output [  0:0] \__mp_partial_high_q[10]__gate ,
  output [  0:0] \__mp_partial_high_q[11]__gate ,
  output [  0:0] \__mp_partial_high_q[12]__gate ,
  output [  0:0] \__mp_partial_high_q[13]__gate ,
  output [  0:0] \__mp_partial_high_q[14]__gate ,
  output [  0:0] \__mp_partial_high_q[15]__gate ,
  output [  0:0] \__mp_partial_high_q[16]__gate ,
  output [  0:0] \__mp_partial_high_q[17]__gate ,
  output [  0:0] \__mp_partial_high_q[18]__gate ,
  output [  0:0] \__mp_partial_high_q[19]__gate ,
  output [  0:0] \__mp_partial_high_q[1]__gate ,
  output [  0:0] \__mp_partial_high_q[20]__gate ,
  output [  0:0] \__mp_partial_high_q[21]__gate ,
  output [  0:0] \__mp_partial_high_q[22]__gate ,
  output [  0:0] \__mp_partial_high_q[23]__gate ,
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
  output [  0:0] \__mp_partial_low_q[12]__gate ,
  output [  0:0] \__mp_partial_low_q[13]__gate ,
  output [  0:0] \__mp_partial_low_q[14]__gate ,
  output [  0:0] \__mp_partial_low_q[15]__gate ,
  output [  0:0] \__mp_partial_low_q[16]__gate ,
  output [  0:0] \__mp_partial_low_q[17]__gate ,
  output [  0:0] \__mp_partial_low_q[18]__gate ,
  output [  0:0] \__mp_partial_low_q[19]__gate ,
  output [  0:0] \__mp_partial_low_q[1]__gate ,
  output [  0:0] \__mp_partial_low_q[20]__gate ,
  output [  0:0] \__mp_partial_low_q[21]__gate ,
  output [  0:0] \__mp_partial_low_q[22]__gate ,
  output [  0:0] \__mp_partial_low_q[23]__gate ,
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
  output [  0:0] \__po_product[16]__gold ,
  output [  0:0] \__po_product[17]__gold ,
  output [  0:0] \__po_product[18]__gold ,
  output [  0:0] \__po_product[19]__gold ,
  output [  0:0] \__po_product[1]__gold ,
  output [  0:0] \__po_product[20]__gold ,
  output [  0:0] \__po_product[21]__gold ,
  output [  0:0] \__po_product[22]__gold ,
  output [  0:0] \__po_product[23]__gold ,
  output [  0:0] \__po_product[24]__gold ,
  output [  0:0] \__po_product[25]__gold ,
  output [  0:0] \__po_product[26]__gold ,
  output [  0:0] \__po_product[27]__gold ,
  output [  0:0] \__po_product[28]__gold ,
  output [  0:0] \__po_product[29]__gold ,
  output [  0:0] \__po_product[2]__gold ,
  output [  0:0] \__po_product[30]__gold ,
  output [  0:0] \__po_product[31]__gold ,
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
  output [  0:0] \__po_product[16]__gate ,
  output [  0:0] \__po_product[17]__gate ,
  output [  0:0] \__po_product[18]__gate ,
  output [  0:0] \__po_product[19]__gate ,
  output [  0:0] \__po_product[1]__gate ,
  output [  0:0] \__po_product[20]__gate ,
  output [  0:0] \__po_product[21]__gate ,
  output [  0:0] \__po_product[22]__gate ,
  output [  0:0] \__po_product[23]__gate ,
  output [  0:0] \__po_product[24]__gate ,
  output [  0:0] \__po_product[25]__gate ,
  output [  0:0] \__po_product[26]__gate ,
  output [  0:0] \__po_product[27]__gate ,
  output [  0:0] \__po_product[28]__gate ,
  output [  0:0] \__po_product[29]__gate ,
  output [  0:0] \__po_product[2]__gate ,
  output [  0:0] \__po_product[30]__gate ,
  output [  0:0] \__po_product[31]__gate ,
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
    .\__pi_a[10] (\__pi_a[10] ),
    .\__pi_a[11] (\__pi_a[11] ),
    .\__pi_a[12] (\__pi_a[12] ),
    .\__pi_a[13] (\__pi_a[13] ),
    .\__pi_a[14] (\__pi_a[14] ),
    .\__pi_a[15] (\__pi_a[15] ),
    .\__pi_a[1] (\__pi_a[1] ),
    .\__pi_a[2] (\__pi_a[2] ),
    .\__pi_a[3] (\__pi_a[3] ),
    .\__pi_a[4] (\__pi_a[4] ),
    .\__pi_a[5] (\__pi_a[5] ),
    .\__pi_a[6] (\__pi_a[6] ),
    .\__pi_a[7] (\__pi_a[7] ),
    .\__pi_a[8] (\__pi_a[8] ),
    .\__pi_a[9] (\__pi_a[9] ),
    .\__pi_b[0] (\__pi_b[0] ),
    .\__pi_b[10] (\__pi_b[10] ),
    .\__pi_b[11] (\__pi_b[11] ),
    .\__pi_b[12] (\__pi_b[12] ),
    .\__pi_b[13] (\__pi_b[13] ),
    .\__pi_b[14] (\__pi_b[14] ),
    .\__pi_b[15] (\__pi_b[15] ),
    .\__pi_b[1] (\__pi_b[1] ),
    .\__pi_b[2] (\__pi_b[2] ),
    .\__pi_b[3] (\__pi_b[3] ),
    .\__pi_b[4] (\__pi_b[4] ),
    .\__pi_b[5] (\__pi_b[5] ),
    .\__pi_b[6] (\__pi_b[6] ),
    .\__pi_b[7] (\__pi_b[7] ),
    .\__pi_b[8] (\__pi_b[8] ),
    .\__pi_b[9] (\__pi_b[9] ),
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
    .\__mp_a_extended[16] (\__mp_a_extended[16]__gold ),
    .\__mp_a_extended[17] (\__mp_a_extended[17]__gold ),
    .\__mp_a_extended[18] (\__mp_a_extended[18]__gold ),
    .\__mp_a_extended[19] (\__mp_a_extended[19]__gold ),
    .\__mp_a_extended[1] (\__mp_a_extended[1]__gold ),
    .\__mp_a_extended[20] (\__mp_a_extended[20]__gold ),
    .\__mp_a_extended[21] (\__mp_a_extended[21]__gold ),
    .\__mp_a_extended[22] (\__mp_a_extended[22]__gold ),
    .\__mp_a_extended[23] (\__mp_a_extended[23]__gold ),
    .\__mp_a_extended[24] (\__mp_a_extended[24]__gold ),
    .\__mp_a_extended[25] (\__mp_a_extended[25]__gold ),
    .\__mp_a_extended[26] (\__mp_a_extended[26]__gold ),
    .\__mp_a_extended[27] (\__mp_a_extended[27]__gold ),
    .\__mp_a_extended[28] (\__mp_a_extended[28]__gold ),
    .\__mp_a_extended[29] (\__mp_a_extended[29]__gold ),
    .\__mp_a_extended[2] (\__mp_a_extended[2]__gold ),
    .\__mp_a_extended[30] (\__mp_a_extended[30]__gold ),
    .\__mp_a_extended[31] (\__mp_a_extended[31]__gold ),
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
    .\__mp_b_high_extended[4] (\__mp_b_high_extended[4]__gold ),
    .\__mp_b_high_extended[5] (\__mp_b_high_extended[5]__gold ),
    .\__mp_b_high_extended[6] (\__mp_b_high_extended[6]__gold ),
    .\__mp_b_high_extended[7] (\__mp_b_high_extended[7]__gold ),
    .\__mp_b_low_extended[0] (\__mp_b_low_extended[0]__gold ),
    .\__mp_b_low_extended[1] (\__mp_b_low_extended[1]__gold ),
    .\__mp_b_low_extended[2] (\__mp_b_low_extended[2]__gold ),
    .\__mp_b_low_extended[3] (\__mp_b_low_extended[3]__gold ),
    .\__mp_b_low_extended[4] (\__mp_b_low_extended[4]__gold ),
    .\__mp_b_low_extended[5] (\__mp_b_low_extended[5]__gold ),
    .\__mp_b_low_extended[6] (\__mp_b_low_extended[6]__gold ),
    .\__mp_b_low_extended[7] (\__mp_b_low_extended[7]__gold ),
    .\__mp_partial_high_q[0] (\__mp_partial_high_q[0]__gold ),
    .\__mp_partial_high_q[10] (\__mp_partial_high_q[10]__gold ),
    .\__mp_partial_high_q[11] (\__mp_partial_high_q[11]__gold ),
    .\__mp_partial_high_q[12] (\__mp_partial_high_q[12]__gold ),
    .\__mp_partial_high_q[13] (\__mp_partial_high_q[13]__gold ),
    .\__mp_partial_high_q[14] (\__mp_partial_high_q[14]__gold ),
    .\__mp_partial_high_q[15] (\__mp_partial_high_q[15]__gold ),
    .\__mp_partial_high_q[16] (\__mp_partial_high_q[16]__gold ),
    .\__mp_partial_high_q[17] (\__mp_partial_high_q[17]__gold ),
    .\__mp_partial_high_q[18] (\__mp_partial_high_q[18]__gold ),
    .\__mp_partial_high_q[19] (\__mp_partial_high_q[19]__gold ),
    .\__mp_partial_high_q[1] (\__mp_partial_high_q[1]__gold ),
    .\__mp_partial_high_q[20] (\__mp_partial_high_q[20]__gold ),
    .\__mp_partial_high_q[21] (\__mp_partial_high_q[21]__gold ),
    .\__mp_partial_high_q[22] (\__mp_partial_high_q[22]__gold ),
    .\__mp_partial_high_q[23] (\__mp_partial_high_q[23]__gold ),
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
    .\__mp_partial_low_q[12] (\__mp_partial_low_q[12]__gold ),
    .\__mp_partial_low_q[13] (\__mp_partial_low_q[13]__gold ),
    .\__mp_partial_low_q[14] (\__mp_partial_low_q[14]__gold ),
    .\__mp_partial_low_q[15] (\__mp_partial_low_q[15]__gold ),
    .\__mp_partial_low_q[16] (\__mp_partial_low_q[16]__gold ),
    .\__mp_partial_low_q[17] (\__mp_partial_low_q[17]__gold ),
    .\__mp_partial_low_q[18] (\__mp_partial_low_q[18]__gold ),
    .\__mp_partial_low_q[19] (\__mp_partial_low_q[19]__gold ),
    .\__mp_partial_low_q[1] (\__mp_partial_low_q[1]__gold ),
    .\__mp_partial_low_q[20] (\__mp_partial_low_q[20]__gold ),
    .\__mp_partial_low_q[21] (\__mp_partial_low_q[21]__gold ),
    .\__mp_partial_low_q[22] (\__mp_partial_low_q[22]__gold ),
    .\__mp_partial_low_q[23] (\__mp_partial_low_q[23]__gold ),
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
    .\__po_product[16] (\__po_product[16]__gold ),
    .\__po_product[17] (\__po_product[17]__gold ),
    .\__po_product[18] (\__po_product[18]__gold ),
    .\__po_product[19] (\__po_product[19]__gold ),
    .\__po_product[1] (\__po_product[1]__gold ),
    .\__po_product[20] (\__po_product[20]__gold ),
    .\__po_product[21] (\__po_product[21]__gold ),
    .\__po_product[22] (\__po_product[22]__gold ),
    .\__po_product[23] (\__po_product[23]__gold ),
    .\__po_product[24] (\__po_product[24]__gold ),
    .\__po_product[25] (\__po_product[25]__gold ),
    .\__po_product[26] (\__po_product[26]__gold ),
    .\__po_product[27] (\__po_product[27]__gold ),
    .\__po_product[28] (\__po_product[28]__gold ),
    .\__po_product[29] (\__po_product[29]__gold ),
    .\__po_product[2] (\__po_product[2]__gold ),
    .\__po_product[30] (\__po_product[30]__gold ),
    .\__po_product[31] (\__po_product[31]__gold ),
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
    .\__pi_a[10] (\__pi_a[10] ),
    .\__pi_a[11] (\__pi_a[11] ),
    .\__pi_a[12] (\__pi_a[12] ),
    .\__pi_a[13] (\__pi_a[13] ),
    .\__pi_a[14] (\__pi_a[14] ),
    .\__pi_a[15] (\__pi_a[15] ),
    .\__pi_a[1] (\__pi_a[1] ),
    .\__pi_a[2] (\__pi_a[2] ),
    .\__pi_a[3] (\__pi_a[3] ),
    .\__pi_a[4] (\__pi_a[4] ),
    .\__pi_a[5] (\__pi_a[5] ),
    .\__pi_a[6] (\__pi_a[6] ),
    .\__pi_a[7] (\__pi_a[7] ),
    .\__pi_a[8] (\__pi_a[8] ),
    .\__pi_a[9] (\__pi_a[9] ),
    .\__pi_b[0] (\__pi_b[0] ),
    .\__pi_b[10] (\__pi_b[10] ),
    .\__pi_b[11] (\__pi_b[11] ),
    .\__pi_b[12] (\__pi_b[12] ),
    .\__pi_b[13] (\__pi_b[13] ),
    .\__pi_b[14] (\__pi_b[14] ),
    .\__pi_b[15] (\__pi_b[15] ),
    .\__pi_b[1] (\__pi_b[1] ),
    .\__pi_b[2] (\__pi_b[2] ),
    .\__pi_b[3] (\__pi_b[3] ),
    .\__pi_b[4] (\__pi_b[4] ),
    .\__pi_b[5] (\__pi_b[5] ),
    .\__pi_b[6] (\__pi_b[6] ),
    .\__pi_b[7] (\__pi_b[7] ),
    .\__pi_b[8] (\__pi_b[8] ),
    .\__pi_b[9] (\__pi_b[9] ),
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
    .\__mp_a_extended[16] (\__mp_a_extended[16]__gate ),
    .\__mp_a_extended[17] (\__mp_a_extended[17]__gate ),
    .\__mp_a_extended[18] (\__mp_a_extended[18]__gate ),
    .\__mp_a_extended[19] (\__mp_a_extended[19]__gate ),
    .\__mp_a_extended[1] (\__mp_a_extended[1]__gate ),
    .\__mp_a_extended[20] (\__mp_a_extended[20]__gate ),
    .\__mp_a_extended[21] (\__mp_a_extended[21]__gate ),
    .\__mp_a_extended[22] (\__mp_a_extended[22]__gate ),
    .\__mp_a_extended[23] (\__mp_a_extended[23]__gate ),
    .\__mp_a_extended[24] (\__mp_a_extended[24]__gate ),
    .\__mp_a_extended[25] (\__mp_a_extended[25]__gate ),
    .\__mp_a_extended[26] (\__mp_a_extended[26]__gate ),
    .\__mp_a_extended[27] (\__mp_a_extended[27]__gate ),
    .\__mp_a_extended[28] (\__mp_a_extended[28]__gate ),
    .\__mp_a_extended[29] (\__mp_a_extended[29]__gate ),
    .\__mp_a_extended[2] (\__mp_a_extended[2]__gate ),
    .\__mp_a_extended[30] (\__mp_a_extended[30]__gate ),
    .\__mp_a_extended[31] (\__mp_a_extended[31]__gate ),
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
    .\__mp_b_high_extended[4] (\__mp_b_high_extended[4]__gate ),
    .\__mp_b_high_extended[5] (\__mp_b_high_extended[5]__gate ),
    .\__mp_b_high_extended[6] (\__mp_b_high_extended[6]__gate ),
    .\__mp_b_high_extended[7] (\__mp_b_high_extended[7]__gate ),
    .\__mp_b_low_extended[0] (\__mp_b_low_extended[0]__gate ),
    .\__mp_b_low_extended[1] (\__mp_b_low_extended[1]__gate ),
    .\__mp_b_low_extended[2] (\__mp_b_low_extended[2]__gate ),
    .\__mp_b_low_extended[3] (\__mp_b_low_extended[3]__gate ),
    .\__mp_b_low_extended[4] (\__mp_b_low_extended[4]__gate ),
    .\__mp_b_low_extended[5] (\__mp_b_low_extended[5]__gate ),
    .\__mp_b_low_extended[6] (\__mp_b_low_extended[6]__gate ),
    .\__mp_b_low_extended[7] (\__mp_b_low_extended[7]__gate ),
    .\__mp_partial_high_q[0] (\__mp_partial_high_q[0]__gate ),
    .\__mp_partial_high_q[10] (\__mp_partial_high_q[10]__gate ),
    .\__mp_partial_high_q[11] (\__mp_partial_high_q[11]__gate ),
    .\__mp_partial_high_q[12] (\__mp_partial_high_q[12]__gate ),
    .\__mp_partial_high_q[13] (\__mp_partial_high_q[13]__gate ),
    .\__mp_partial_high_q[14] (\__mp_partial_high_q[14]__gate ),
    .\__mp_partial_high_q[15] (\__mp_partial_high_q[15]__gate ),
    .\__mp_partial_high_q[16] (\__mp_partial_high_q[16]__gate ),
    .\__mp_partial_high_q[17] (\__mp_partial_high_q[17]__gate ),
    .\__mp_partial_high_q[18] (\__mp_partial_high_q[18]__gate ),
    .\__mp_partial_high_q[19] (\__mp_partial_high_q[19]__gate ),
    .\__mp_partial_high_q[1] (\__mp_partial_high_q[1]__gate ),
    .\__mp_partial_high_q[20] (\__mp_partial_high_q[20]__gate ),
    .\__mp_partial_high_q[21] (\__mp_partial_high_q[21]__gate ),
    .\__mp_partial_high_q[22] (\__mp_partial_high_q[22]__gate ),
    .\__mp_partial_high_q[23] (\__mp_partial_high_q[23]__gate ),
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
    .\__mp_partial_low_q[12] (\__mp_partial_low_q[12]__gate ),
    .\__mp_partial_low_q[13] (\__mp_partial_low_q[13]__gate ),
    .\__mp_partial_low_q[14] (\__mp_partial_low_q[14]__gate ),
    .\__mp_partial_low_q[15] (\__mp_partial_low_q[15]__gate ),
    .\__mp_partial_low_q[16] (\__mp_partial_low_q[16]__gate ),
    .\__mp_partial_low_q[17] (\__mp_partial_low_q[17]__gate ),
    .\__mp_partial_low_q[18] (\__mp_partial_low_q[18]__gate ),
    .\__mp_partial_low_q[19] (\__mp_partial_low_q[19]__gate ),
    .\__mp_partial_low_q[1] (\__mp_partial_low_q[1]__gate ),
    .\__mp_partial_low_q[20] (\__mp_partial_low_q[20]__gate ),
    .\__mp_partial_low_q[21] (\__mp_partial_low_q[21]__gate ),
    .\__mp_partial_low_q[22] (\__mp_partial_low_q[22]__gate ),
    .\__mp_partial_low_q[23] (\__mp_partial_low_q[23]__gate ),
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
    .\__po_product[16] (\__po_product[16]__gate ),
    .\__po_product[17] (\__po_product[17]__gate ),
    .\__po_product[18] (\__po_product[18]__gate ),
    .\__po_product[19] (\__po_product[19]__gate ),
    .\__po_product[1] (\__po_product[1]__gate ),
    .\__po_product[20] (\__po_product[20]__gate ),
    .\__po_product[21] (\__po_product[21]__gate ),
    .\__po_product[22] (\__po_product[22]__gate ),
    .\__po_product[23] (\__po_product[23]__gate ),
    .\__po_product[24] (\__po_product[24]__gate ),
    .\__po_product[25] (\__po_product[25]__gate ),
    .\__po_product[26] (\__po_product[26]__gate ),
    .\__po_product[27] (\__po_product[27]__gate ),
    .\__po_product[28] (\__po_product[28]__gate ),
    .\__po_product[29] (\__po_product[29]__gate ),
    .\__po_product[2] (\__po_product[2]__gate ),
    .\__po_product[30] (\__po_product[30]__gate ),
    .\__po_product[31] (\__po_product[31]__gate ),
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
  miter_def_prop #(1, "assume") \__pi_a[10]__assume (\__pi_a[10] );
  miter_def_prop #(1, "assume") \__pi_a[11]__assume (\__pi_a[11] );
  miter_def_prop #(1, "assume") \__pi_a[12]__assume (\__pi_a[12] );
  miter_def_prop #(1, "assume") \__pi_a[13]__assume (\__pi_a[13] );
  miter_def_prop #(1, "assume") \__pi_a[14]__assume (\__pi_a[14] );
  miter_def_prop #(1, "assume") \__pi_a[15]__assume (\__pi_a[15] );
  miter_def_prop #(1, "assume") \__pi_a[1]__assume (\__pi_a[1] );
  miter_def_prop #(1, "assume") \__pi_a[2]__assume (\__pi_a[2] );
  miter_def_prop #(1, "assume") \__pi_a[3]__assume (\__pi_a[3] );
  miter_def_prop #(1, "assume") \__pi_a[4]__assume (\__pi_a[4] );
  miter_def_prop #(1, "assume") \__pi_a[5]__assume (\__pi_a[5] );
  miter_def_prop #(1, "assume") \__pi_a[6]__assume (\__pi_a[6] );
  miter_def_prop #(1, "assume") \__pi_a[7]__assume (\__pi_a[7] );
  miter_def_prop #(1, "assume") \__pi_a[8]__assume (\__pi_a[8] );
  miter_def_prop #(1, "assume") \__pi_a[9]__assume (\__pi_a[9] );
  miter_def_prop #(1, "assume") \__pi_b[0]__assume (\__pi_b[0] );
  miter_def_prop #(1, "assume") \__pi_b[10]__assume (\__pi_b[10] );
  miter_def_prop #(1, "assume") \__pi_b[11]__assume (\__pi_b[11] );
  miter_def_prop #(1, "assume") \__pi_b[12]__assume (\__pi_b[12] );
  miter_def_prop #(1, "assume") \__pi_b[13]__assume (\__pi_b[13] );
  miter_def_prop #(1, "assume") \__pi_b[14]__assume (\__pi_b[14] );
  miter_def_prop #(1, "assume") \__pi_b[15]__assume (\__pi_b[15] );
  miter_def_prop #(1, "assume") \__pi_b[1]__assume (\__pi_b[1] );
  miter_def_prop #(1, "assume") \__pi_b[2]__assume (\__pi_b[2] );
  miter_def_prop #(1, "assume") \__pi_b[3]__assume (\__pi_b[3] );
  miter_def_prop #(1, "assume") \__pi_b[4]__assume (\__pi_b[4] );
  miter_def_prop #(1, "assume") \__pi_b[5]__assume (\__pi_b[5] );
  miter_def_prop #(1, "assume") \__pi_b[6]__assume (\__pi_b[6] );
  miter_def_prop #(1, "assume") \__pi_b[7]__assume (\__pi_b[7] );
  miter_def_prop #(1, "assume") \__pi_b[8]__assume (\__pi_b[8] );
  miter_def_prop #(1, "assume") \__pi_b[9]__assume (\__pi_b[9] );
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
  miter_cmp_prop #(1, "assert") \__mp_a_extended[16]__assert (\__mp_a_extended[16]__gold , \__mp_a_extended[16]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[17]__assert (\__mp_a_extended[17]__gold , \__mp_a_extended[17]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[18]__assert (\__mp_a_extended[18]__gold , \__mp_a_extended[18]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[19]__assert (\__mp_a_extended[19]__gold , \__mp_a_extended[19]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[1]__assert (\__mp_a_extended[1]__gold , \__mp_a_extended[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[20]__assert (\__mp_a_extended[20]__gold , \__mp_a_extended[20]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[21]__assert (\__mp_a_extended[21]__gold , \__mp_a_extended[21]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[22]__assert (\__mp_a_extended[22]__gold , \__mp_a_extended[22]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[23]__assert (\__mp_a_extended[23]__gold , \__mp_a_extended[23]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[24]__assert (\__mp_a_extended[24]__gold , \__mp_a_extended[24]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[25]__assert (\__mp_a_extended[25]__gold , \__mp_a_extended[25]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[26]__assert (\__mp_a_extended[26]__gold , \__mp_a_extended[26]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[27]__assert (\__mp_a_extended[27]__gold , \__mp_a_extended[27]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[28]__assert (\__mp_a_extended[28]__gold , \__mp_a_extended[28]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[29]__assert (\__mp_a_extended[29]__gold , \__mp_a_extended[29]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[2]__assert (\__mp_a_extended[2]__gold , \__mp_a_extended[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[30]__assert (\__mp_a_extended[30]__gold , \__mp_a_extended[30]__gate );
  miter_cmp_prop #(1, "assert") \__mp_a_extended[31]__assert (\__mp_a_extended[31]__gold , \__mp_a_extended[31]__gate );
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
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[4]__assert (\__mp_b_high_extended[4]__gold , \__mp_b_high_extended[4]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[5]__assert (\__mp_b_high_extended[5]__gold , \__mp_b_high_extended[5]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[6]__assert (\__mp_b_high_extended[6]__gold , \__mp_b_high_extended[6]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_high_extended[7]__assert (\__mp_b_high_extended[7]__gold , \__mp_b_high_extended[7]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[0]__assert (\__mp_b_low_extended[0]__gold , \__mp_b_low_extended[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[1]__assert (\__mp_b_low_extended[1]__gold , \__mp_b_low_extended[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[2]__assert (\__mp_b_low_extended[2]__gold , \__mp_b_low_extended[2]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[3]__assert (\__mp_b_low_extended[3]__gold , \__mp_b_low_extended[3]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[4]__assert (\__mp_b_low_extended[4]__gold , \__mp_b_low_extended[4]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[5]__assert (\__mp_b_low_extended[5]__gold , \__mp_b_low_extended[5]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[6]__assert (\__mp_b_low_extended[6]__gold , \__mp_b_low_extended[6]__gate );
  miter_cmp_prop #(1, "assert") \__mp_b_low_extended[7]__assert (\__mp_b_low_extended[7]__gold , \__mp_b_low_extended[7]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[0]__assert (\__mp_partial_high_q[0]__gold , \__mp_partial_high_q[0]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[10]__assert (\__mp_partial_high_q[10]__gold , \__mp_partial_high_q[10]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[11]__assert (\__mp_partial_high_q[11]__gold , \__mp_partial_high_q[11]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[12]__assert (\__mp_partial_high_q[12]__gold , \__mp_partial_high_q[12]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[13]__assert (\__mp_partial_high_q[13]__gold , \__mp_partial_high_q[13]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[14]__assert (\__mp_partial_high_q[14]__gold , \__mp_partial_high_q[14]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[15]__assert (\__mp_partial_high_q[15]__gold , \__mp_partial_high_q[15]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[16]__assert (\__mp_partial_high_q[16]__gold , \__mp_partial_high_q[16]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[17]__assert (\__mp_partial_high_q[17]__gold , \__mp_partial_high_q[17]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[18]__assert (\__mp_partial_high_q[18]__gold , \__mp_partial_high_q[18]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[19]__assert (\__mp_partial_high_q[19]__gold , \__mp_partial_high_q[19]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[1]__assert (\__mp_partial_high_q[1]__gold , \__mp_partial_high_q[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[20]__assert (\__mp_partial_high_q[20]__gold , \__mp_partial_high_q[20]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[21]__assert (\__mp_partial_high_q[21]__gold , \__mp_partial_high_q[21]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[22]__assert (\__mp_partial_high_q[22]__gold , \__mp_partial_high_q[22]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_high_q[23]__assert (\__mp_partial_high_q[23]__gold , \__mp_partial_high_q[23]__gate );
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
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[12]__assert (\__mp_partial_low_q[12]__gold , \__mp_partial_low_q[12]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[13]__assert (\__mp_partial_low_q[13]__gold , \__mp_partial_low_q[13]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[14]__assert (\__mp_partial_low_q[14]__gold , \__mp_partial_low_q[14]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[15]__assert (\__mp_partial_low_q[15]__gold , \__mp_partial_low_q[15]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[16]__assert (\__mp_partial_low_q[16]__gold , \__mp_partial_low_q[16]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[17]__assert (\__mp_partial_low_q[17]__gold , \__mp_partial_low_q[17]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[18]__assert (\__mp_partial_low_q[18]__gold , \__mp_partial_low_q[18]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[19]__assert (\__mp_partial_low_q[19]__gold , \__mp_partial_low_q[19]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[1]__assert (\__mp_partial_low_q[1]__gold , \__mp_partial_low_q[1]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[20]__assert (\__mp_partial_low_q[20]__gold , \__mp_partial_low_q[20]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[21]__assert (\__mp_partial_low_q[21]__gold , \__mp_partial_low_q[21]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[22]__assert (\__mp_partial_low_q[22]__gold , \__mp_partial_low_q[22]__gate );
  miter_cmp_prop #(1, "assert") \__mp_partial_low_q[23]__assert (\__mp_partial_low_q[23]__gold , \__mp_partial_low_q[23]__gate );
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
  miter_cmp_prop #(1, "assert") \__po_product[16]__assert (\__po_product[16]__gold , \__po_product[16]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[17]__assert (\__po_product[17]__gold , \__po_product[17]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[18]__assert (\__po_product[18]__gold , \__po_product[18]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[19]__assert (\__po_product[19]__gold , \__po_product[19]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[1]__assert (\__po_product[1]__gold , \__po_product[1]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[20]__assert (\__po_product[20]__gold , \__po_product[20]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[21]__assert (\__po_product[21]__gold , \__po_product[21]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[22]__assert (\__po_product[22]__gold , \__po_product[22]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[23]__assert (\__po_product[23]__gold , \__po_product[23]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[24]__assert (\__po_product[24]__gold , \__po_product[24]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[25]__assert (\__po_product[25]__gold , \__po_product[25]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[26]__assert (\__po_product[26]__gold , \__po_product[26]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[27]__assert (\__po_product[27]__gold , \__po_product[27]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[28]__assert (\__po_product[28]__gold , \__po_product[28]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[29]__assert (\__po_product[29]__gold , \__po_product[29]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[2]__assert (\__po_product[2]__gold , \__po_product[2]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[30]__assert (\__po_product[30]__gold , \__po_product[30]__gate );
  miter_cmp_prop #(1, "assert") \__po_product[31]__assert (\__po_product[31]__gold , \__po_product[31]__gate );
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
  miter_def_prop #(1, "cover") \__mp_a_extended[16]__gold_cover (\__mp_a_extended[16]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[17]__gold_cover (\__mp_a_extended[17]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[18]__gold_cover (\__mp_a_extended[18]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[19]__gold_cover (\__mp_a_extended[19]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[1]__gold_cover (\__mp_a_extended[1]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[20]__gold_cover (\__mp_a_extended[20]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[21]__gold_cover (\__mp_a_extended[21]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[22]__gold_cover (\__mp_a_extended[22]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[23]__gold_cover (\__mp_a_extended[23]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[24]__gold_cover (\__mp_a_extended[24]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[25]__gold_cover (\__mp_a_extended[25]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[26]__gold_cover (\__mp_a_extended[26]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[27]__gold_cover (\__mp_a_extended[27]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[28]__gold_cover (\__mp_a_extended[28]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[29]__gold_cover (\__mp_a_extended[29]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[2]__gold_cover (\__mp_a_extended[2]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[30]__gold_cover (\__mp_a_extended[30]__gold );
  miter_def_prop #(1, "cover") \__mp_a_extended[31]__gold_cover (\__mp_a_extended[31]__gold );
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
  miter_def_prop #(1, "cover") \__mp_b_high_extended[4]__gold_cover (\__mp_b_high_extended[4]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[5]__gold_cover (\__mp_b_high_extended[5]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[6]__gold_cover (\__mp_b_high_extended[6]__gold );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[7]__gold_cover (\__mp_b_high_extended[7]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[0]__gold_cover (\__mp_b_low_extended[0]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[1]__gold_cover (\__mp_b_low_extended[1]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[2]__gold_cover (\__mp_b_low_extended[2]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[3]__gold_cover (\__mp_b_low_extended[3]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[4]__gold_cover (\__mp_b_low_extended[4]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[5]__gold_cover (\__mp_b_low_extended[5]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[6]__gold_cover (\__mp_b_low_extended[6]__gold );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[7]__gold_cover (\__mp_b_low_extended[7]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[0]__gold_cover (\__mp_partial_high_q[0]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[10]__gold_cover (\__mp_partial_high_q[10]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[11]__gold_cover (\__mp_partial_high_q[11]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[12]__gold_cover (\__mp_partial_high_q[12]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[13]__gold_cover (\__mp_partial_high_q[13]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[14]__gold_cover (\__mp_partial_high_q[14]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[15]__gold_cover (\__mp_partial_high_q[15]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[16]__gold_cover (\__mp_partial_high_q[16]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[17]__gold_cover (\__mp_partial_high_q[17]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[18]__gold_cover (\__mp_partial_high_q[18]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[19]__gold_cover (\__mp_partial_high_q[19]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[1]__gold_cover (\__mp_partial_high_q[1]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[20]__gold_cover (\__mp_partial_high_q[20]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[21]__gold_cover (\__mp_partial_high_q[21]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[22]__gold_cover (\__mp_partial_high_q[22]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[23]__gold_cover (\__mp_partial_high_q[23]__gold );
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
  miter_def_prop #(1, "cover") \__mp_partial_low_q[12]__gold_cover (\__mp_partial_low_q[12]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[13]__gold_cover (\__mp_partial_low_q[13]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[14]__gold_cover (\__mp_partial_low_q[14]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[15]__gold_cover (\__mp_partial_low_q[15]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[16]__gold_cover (\__mp_partial_low_q[16]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[17]__gold_cover (\__mp_partial_low_q[17]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[18]__gold_cover (\__mp_partial_low_q[18]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[19]__gold_cover (\__mp_partial_low_q[19]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[1]__gold_cover (\__mp_partial_low_q[1]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[20]__gold_cover (\__mp_partial_low_q[20]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[21]__gold_cover (\__mp_partial_low_q[21]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[22]__gold_cover (\__mp_partial_low_q[22]__gold );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[23]__gold_cover (\__mp_partial_low_q[23]__gold );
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
  miter_def_prop #(1, "cover") \__mp_a_extended[16]__gate_cover (\__mp_a_extended[16]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[17]__gate_cover (\__mp_a_extended[17]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[18]__gate_cover (\__mp_a_extended[18]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[19]__gate_cover (\__mp_a_extended[19]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[1]__gate_cover (\__mp_a_extended[1]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[20]__gate_cover (\__mp_a_extended[20]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[21]__gate_cover (\__mp_a_extended[21]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[22]__gate_cover (\__mp_a_extended[22]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[23]__gate_cover (\__mp_a_extended[23]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[24]__gate_cover (\__mp_a_extended[24]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[25]__gate_cover (\__mp_a_extended[25]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[26]__gate_cover (\__mp_a_extended[26]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[27]__gate_cover (\__mp_a_extended[27]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[28]__gate_cover (\__mp_a_extended[28]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[29]__gate_cover (\__mp_a_extended[29]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[2]__gate_cover (\__mp_a_extended[2]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[30]__gate_cover (\__mp_a_extended[30]__gate );
  miter_def_prop #(1, "cover") \__mp_a_extended[31]__gate_cover (\__mp_a_extended[31]__gate );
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
  miter_def_prop #(1, "cover") \__mp_b_high_extended[4]__gate_cover (\__mp_b_high_extended[4]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[5]__gate_cover (\__mp_b_high_extended[5]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[6]__gate_cover (\__mp_b_high_extended[6]__gate );
  miter_def_prop #(1, "cover") \__mp_b_high_extended[7]__gate_cover (\__mp_b_high_extended[7]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[0]__gate_cover (\__mp_b_low_extended[0]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[1]__gate_cover (\__mp_b_low_extended[1]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[2]__gate_cover (\__mp_b_low_extended[2]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[3]__gate_cover (\__mp_b_low_extended[3]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[4]__gate_cover (\__mp_b_low_extended[4]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[5]__gate_cover (\__mp_b_low_extended[5]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[6]__gate_cover (\__mp_b_low_extended[6]__gate );
  miter_def_prop #(1, "cover") \__mp_b_low_extended[7]__gate_cover (\__mp_b_low_extended[7]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[0]__gate_cover (\__mp_partial_high_q[0]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[10]__gate_cover (\__mp_partial_high_q[10]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[11]__gate_cover (\__mp_partial_high_q[11]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[12]__gate_cover (\__mp_partial_high_q[12]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[13]__gate_cover (\__mp_partial_high_q[13]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[14]__gate_cover (\__mp_partial_high_q[14]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[15]__gate_cover (\__mp_partial_high_q[15]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[16]__gate_cover (\__mp_partial_high_q[16]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[17]__gate_cover (\__mp_partial_high_q[17]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[18]__gate_cover (\__mp_partial_high_q[18]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[19]__gate_cover (\__mp_partial_high_q[19]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[1]__gate_cover (\__mp_partial_high_q[1]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[20]__gate_cover (\__mp_partial_high_q[20]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[21]__gate_cover (\__mp_partial_high_q[21]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[22]__gate_cover (\__mp_partial_high_q[22]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_high_q[23]__gate_cover (\__mp_partial_high_q[23]__gate );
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
  miter_def_prop #(1, "cover") \__mp_partial_low_q[12]__gate_cover (\__mp_partial_low_q[12]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[13]__gate_cover (\__mp_partial_low_q[13]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[14]__gate_cover (\__mp_partial_low_q[14]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[15]__gate_cover (\__mp_partial_low_q[15]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[16]__gate_cover (\__mp_partial_low_q[16]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[17]__gate_cover (\__mp_partial_low_q[17]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[18]__gate_cover (\__mp_partial_low_q[18]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[19]__gate_cover (\__mp_partial_low_q[19]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[1]__gate_cover (\__mp_partial_low_q[1]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[20]__gate_cover (\__mp_partial_low_q[20]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[21]__gate_cover (\__mp_partial_low_q[21]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[22]__gate_cover (\__mp_partial_low_q[22]__gate );
  miter_def_prop #(1, "cover") \__mp_partial_low_q[23]__gate_cover (\__mp_partial_low_q[23]__gate );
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
  miter_def_prop #(1, "cover") \__po_product[16]__gold_cover (\__po_product[16]__gold );
  miter_def_prop #(1, "cover") \__po_product[17]__gold_cover (\__po_product[17]__gold );
  miter_def_prop #(1, "cover") \__po_product[18]__gold_cover (\__po_product[18]__gold );
  miter_def_prop #(1, "cover") \__po_product[19]__gold_cover (\__po_product[19]__gold );
  miter_def_prop #(1, "cover") \__po_product[1]__gold_cover (\__po_product[1]__gold );
  miter_def_prop #(1, "cover") \__po_product[20]__gold_cover (\__po_product[20]__gold );
  miter_def_prop #(1, "cover") \__po_product[21]__gold_cover (\__po_product[21]__gold );
  miter_def_prop #(1, "cover") \__po_product[22]__gold_cover (\__po_product[22]__gold );
  miter_def_prop #(1, "cover") \__po_product[23]__gold_cover (\__po_product[23]__gold );
  miter_def_prop #(1, "cover") \__po_product[24]__gold_cover (\__po_product[24]__gold );
  miter_def_prop #(1, "cover") \__po_product[25]__gold_cover (\__po_product[25]__gold );
  miter_def_prop #(1, "cover") \__po_product[26]__gold_cover (\__po_product[26]__gold );
  miter_def_prop #(1, "cover") \__po_product[27]__gold_cover (\__po_product[27]__gold );
  miter_def_prop #(1, "cover") \__po_product[28]__gold_cover (\__po_product[28]__gold );
  miter_def_prop #(1, "cover") \__po_product[29]__gold_cover (\__po_product[29]__gold );
  miter_def_prop #(1, "cover") \__po_product[2]__gold_cover (\__po_product[2]__gold );
  miter_def_prop #(1, "cover") \__po_product[30]__gold_cover (\__po_product[30]__gold );
  miter_def_prop #(1, "cover") \__po_product[31]__gold_cover (\__po_product[31]__gold );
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
  miter_def_prop #(1, "cover") \__po_product[16]__gate_cover (\__po_product[16]__gate );
  miter_def_prop #(1, "cover") \__po_product[17]__gate_cover (\__po_product[17]__gate );
  miter_def_prop #(1, "cover") \__po_product[18]__gate_cover (\__po_product[18]__gate );
  miter_def_prop #(1, "cover") \__po_product[19]__gate_cover (\__po_product[19]__gate );
  miter_def_prop #(1, "cover") \__po_product[1]__gate_cover (\__po_product[1]__gate );
  miter_def_prop #(1, "cover") \__po_product[20]__gate_cover (\__po_product[20]__gate );
  miter_def_prop #(1, "cover") \__po_product[21]__gate_cover (\__po_product[21]__gate );
  miter_def_prop #(1, "cover") \__po_product[22]__gate_cover (\__po_product[22]__gate );
  miter_def_prop #(1, "cover") \__po_product[23]__gate_cover (\__po_product[23]__gate );
  miter_def_prop #(1, "cover") \__po_product[24]__gate_cover (\__po_product[24]__gate );
  miter_def_prop #(1, "cover") \__po_product[25]__gate_cover (\__po_product[25]__gate );
  miter_def_prop #(1, "cover") \__po_product[26]__gate_cover (\__po_product[26]__gate );
  miter_def_prop #(1, "cover") \__po_product[27]__gate_cover (\__po_product[27]__gate );
  miter_def_prop #(1, "cover") \__po_product[28]__gate_cover (\__po_product[28]__gate );
  miter_def_prop #(1, "cover") \__po_product[29]__gate_cover (\__po_product[29]__gate );
  miter_def_prop #(1, "cover") \__po_product[2]__gate_cover (\__po_product[2]__gate );
  miter_def_prop #(1, "cover") \__po_product[30]__gate_cover (\__po_product[30]__gate );
  miter_def_prop #(1, "cover") \__po_product[31]__gate_cover (\__po_product[31]__gate );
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
  input  [  0:0] \__pi_a[10] ,
  input  [  0:0] \__pi_a[11] ,
  input  [  0:0] \__pi_a[12] ,
  input  [  0:0] \__pi_a[13] ,
  input  [  0:0] \__pi_a[14] ,
  input  [  0:0] \__pi_a[15] ,
  input  [  0:0] \__pi_a[1] ,
  input  [  0:0] \__pi_a[2] ,
  input  [  0:0] \__pi_a[3] ,
  input  [  0:0] \__pi_a[4] ,
  input  [  0:0] \__pi_a[5] ,
  input  [  0:0] \__pi_a[6] ,
  input  [  0:0] \__pi_a[7] ,
  input  [  0:0] \__pi_a[8] ,
  input  [  0:0] \__pi_a[9] ,
  input  [  0:0] \__pi_b[0] ,
  input  [  0:0] \__pi_b[10] ,
  input  [  0:0] \__pi_b[11] ,
  input  [  0:0] \__pi_b[12] ,
  input  [  0:0] \__pi_b[13] ,
  input  [  0:0] \__pi_b[14] ,
  input  [  0:0] \__pi_b[15] ,
  input  [  0:0] \__pi_b[1] ,
  input  [  0:0] \__pi_b[2] ,
  input  [  0:0] \__pi_b[3] ,
  input  [  0:0] \__pi_b[4] ,
  input  [  0:0] \__pi_b[5] ,
  input  [  0:0] \__pi_b[6] ,
  input  [  0:0] \__pi_b[7] ,
  input  [  0:0] \__pi_b[8] ,
  input  [  0:0] \__pi_b[9] ,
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
  output [  0:0] \__mp_a_extended[16] ,
  output [  0:0] \__mp_a_extended[17] ,
  output [  0:0] \__mp_a_extended[18] ,
  output [  0:0] \__mp_a_extended[19] ,
  output [  0:0] \__mp_a_extended[1] ,
  output [  0:0] \__mp_a_extended[20] ,
  output [  0:0] \__mp_a_extended[21] ,
  output [  0:0] \__mp_a_extended[22] ,
  output [  0:0] \__mp_a_extended[23] ,
  output [  0:0] \__mp_a_extended[24] ,
  output [  0:0] \__mp_a_extended[25] ,
  output [  0:0] \__mp_a_extended[26] ,
  output [  0:0] \__mp_a_extended[27] ,
  output [  0:0] \__mp_a_extended[28] ,
  output [  0:0] \__mp_a_extended[29] ,
  output [  0:0] \__mp_a_extended[2] ,
  output [  0:0] \__mp_a_extended[30] ,
  output [  0:0] \__mp_a_extended[31] ,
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
  output [  0:0] \__mp_b_high_extended[4] ,
  output [  0:0] \__mp_b_high_extended[5] ,
  output [  0:0] \__mp_b_high_extended[6] ,
  output [  0:0] \__mp_b_high_extended[7] ,
  output [  0:0] \__mp_b_low_extended[0] ,
  output [  0:0] \__mp_b_low_extended[1] ,
  output [  0:0] \__mp_b_low_extended[2] ,
  output [  0:0] \__mp_b_low_extended[3] ,
  output [  0:0] \__mp_b_low_extended[4] ,
  output [  0:0] \__mp_b_low_extended[5] ,
  output [  0:0] \__mp_b_low_extended[6] ,
  output [  0:0] \__mp_b_low_extended[7] ,
  output [  0:0] \__mp_partial_high_q[0] ,
  output [  0:0] \__mp_partial_high_q[10] ,
  output [  0:0] \__mp_partial_high_q[11] ,
  output [  0:0] \__mp_partial_high_q[12] ,
  output [  0:0] \__mp_partial_high_q[13] ,
  output [  0:0] \__mp_partial_high_q[14] ,
  output [  0:0] \__mp_partial_high_q[15] ,
  output [  0:0] \__mp_partial_high_q[16] ,
  output [  0:0] \__mp_partial_high_q[17] ,
  output [  0:0] \__mp_partial_high_q[18] ,
  output [  0:0] \__mp_partial_high_q[19] ,
  output [  0:0] \__mp_partial_high_q[1] ,
  output [  0:0] \__mp_partial_high_q[20] ,
  output [  0:0] \__mp_partial_high_q[21] ,
  output [  0:0] \__mp_partial_high_q[22] ,
  output [  0:0] \__mp_partial_high_q[23] ,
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
  output [  0:0] \__mp_partial_low_q[12] ,
  output [  0:0] \__mp_partial_low_q[13] ,
  output [  0:0] \__mp_partial_low_q[14] ,
  output [  0:0] \__mp_partial_low_q[15] ,
  output [  0:0] \__mp_partial_low_q[16] ,
  output [  0:0] \__mp_partial_low_q[17] ,
  output [  0:0] \__mp_partial_low_q[18] ,
  output [  0:0] \__mp_partial_low_q[19] ,
  output [  0:0] \__mp_partial_low_q[1] ,
  output [  0:0] \__mp_partial_low_q[20] ,
  output [  0:0] \__mp_partial_low_q[21] ,
  output [  0:0] \__mp_partial_low_q[22] ,
  output [  0:0] \__mp_partial_low_q[23] ,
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
  output [  0:0] \__po_product[16] ,
  output [  0:0] \__po_product[17] ,
  output [  0:0] \__po_product[18] ,
  output [  0:0] \__po_product[19] ,
  output [  0:0] \__po_product[1] ,
  output [  0:0] \__po_product[20] ,
  output [  0:0] \__po_product[21] ,
  output [  0:0] \__po_product[22] ,
  output [  0:0] \__po_product[23] ,
  output [  0:0] \__po_product[24] ,
  output [  0:0] \__po_product[25] ,
  output [  0:0] \__po_product[26] ,
  output [  0:0] \__po_product[27] ,
  output [  0:0] \__po_product[28] ,
  output [  0:0] \__po_product[29] ,
  output [  0:0] \__po_product[2] ,
  output [  0:0] \__po_product[30] ,
  output [  0:0] \__po_product[31] ,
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
  input  [  0:0] \__pi_a[10] ,
  input  [  0:0] \__pi_a[11] ,
  input  [  0:0] \__pi_a[12] ,
  input  [  0:0] \__pi_a[13] ,
  input  [  0:0] \__pi_a[14] ,
  input  [  0:0] \__pi_a[15] ,
  input  [  0:0] \__pi_a[1] ,
  input  [  0:0] \__pi_a[2] ,
  input  [  0:0] \__pi_a[3] ,
  input  [  0:0] \__pi_a[4] ,
  input  [  0:0] \__pi_a[5] ,
  input  [  0:0] \__pi_a[6] ,
  input  [  0:0] \__pi_a[7] ,
  input  [  0:0] \__pi_a[8] ,
  input  [  0:0] \__pi_a[9] ,
  input  [  0:0] \__pi_b[0] ,
  input  [  0:0] \__pi_b[10] ,
  input  [  0:0] \__pi_b[11] ,
  input  [  0:0] \__pi_b[12] ,
  input  [  0:0] \__pi_b[13] ,
  input  [  0:0] \__pi_b[14] ,
  input  [  0:0] \__pi_b[15] ,
  input  [  0:0] \__pi_b[1] ,
  input  [  0:0] \__pi_b[2] ,
  input  [  0:0] \__pi_b[3] ,
  input  [  0:0] \__pi_b[4] ,
  input  [  0:0] \__pi_b[5] ,
  input  [  0:0] \__pi_b[6] ,
  input  [  0:0] \__pi_b[7] ,
  input  [  0:0] \__pi_b[8] ,
  input  [  0:0] \__pi_b[9] ,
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
  output [  0:0] \__mp_a_extended[16] ,
  output [  0:0] \__mp_a_extended[17] ,
  output [  0:0] \__mp_a_extended[18] ,
  output [  0:0] \__mp_a_extended[19] ,
  output [  0:0] \__mp_a_extended[1] ,
  output [  0:0] \__mp_a_extended[20] ,
  output [  0:0] \__mp_a_extended[21] ,
  output [  0:0] \__mp_a_extended[22] ,
  output [  0:0] \__mp_a_extended[23] ,
  output [  0:0] \__mp_a_extended[24] ,
  output [  0:0] \__mp_a_extended[25] ,
  output [  0:0] \__mp_a_extended[26] ,
  output [  0:0] \__mp_a_extended[27] ,
  output [  0:0] \__mp_a_extended[28] ,
  output [  0:0] \__mp_a_extended[29] ,
  output [  0:0] \__mp_a_extended[2] ,
  output [  0:0] \__mp_a_extended[30] ,
  output [  0:0] \__mp_a_extended[31] ,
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
  output [  0:0] \__mp_b_high_extended[4] ,
  output [  0:0] \__mp_b_high_extended[5] ,
  output [  0:0] \__mp_b_high_extended[6] ,
  output [  0:0] \__mp_b_high_extended[7] ,
  output [  0:0] \__mp_b_low_extended[0] ,
  output [  0:0] \__mp_b_low_extended[1] ,
  output [  0:0] \__mp_b_low_extended[2] ,
  output [  0:0] \__mp_b_low_extended[3] ,
  output [  0:0] \__mp_b_low_extended[4] ,
  output [  0:0] \__mp_b_low_extended[5] ,
  output [  0:0] \__mp_b_low_extended[6] ,
  output [  0:0] \__mp_b_low_extended[7] ,
  output [  0:0] \__mp_partial_high_q[0] ,
  output [  0:0] \__mp_partial_high_q[10] ,
  output [  0:0] \__mp_partial_high_q[11] ,
  output [  0:0] \__mp_partial_high_q[12] ,
  output [  0:0] \__mp_partial_high_q[13] ,
  output [  0:0] \__mp_partial_high_q[14] ,
  output [  0:0] \__mp_partial_high_q[15] ,
  output [  0:0] \__mp_partial_high_q[16] ,
  output [  0:0] \__mp_partial_high_q[17] ,
  output [  0:0] \__mp_partial_high_q[18] ,
  output [  0:0] \__mp_partial_high_q[19] ,
  output [  0:0] \__mp_partial_high_q[1] ,
  output [  0:0] \__mp_partial_high_q[20] ,
  output [  0:0] \__mp_partial_high_q[21] ,
  output [  0:0] \__mp_partial_high_q[22] ,
  output [  0:0] \__mp_partial_high_q[23] ,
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
  output [  0:0] \__mp_partial_low_q[12] ,
  output [  0:0] \__mp_partial_low_q[13] ,
  output [  0:0] \__mp_partial_low_q[14] ,
  output [  0:0] \__mp_partial_low_q[15] ,
  output [  0:0] \__mp_partial_low_q[16] ,
  output [  0:0] \__mp_partial_low_q[17] ,
  output [  0:0] \__mp_partial_low_q[18] ,
  output [  0:0] \__mp_partial_low_q[19] ,
  output [  0:0] \__mp_partial_low_q[1] ,
  output [  0:0] \__mp_partial_low_q[20] ,
  output [  0:0] \__mp_partial_low_q[21] ,
  output [  0:0] \__mp_partial_low_q[22] ,
  output [  0:0] \__mp_partial_low_q[23] ,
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
  output [  0:0] \__po_product[16] ,
  output [  0:0] \__po_product[17] ,
  output [  0:0] \__po_product[18] ,
  output [  0:0] \__po_product[19] ,
  output [  0:0] \__po_product[1] ,
  output [  0:0] \__po_product[20] ,
  output [  0:0] \__po_product[21] ,
  output [  0:0] \__po_product[22] ,
  output [  0:0] \__po_product[23] ,
  output [  0:0] \__po_product[24] ,
  output [  0:0] \__po_product[25] ,
  output [  0:0] \__po_product[26] ,
  output [  0:0] \__po_product[27] ,
  output [  0:0] \__po_product[28] ,
  output [  0:0] \__po_product[29] ,
  output [  0:0] \__po_product[2] ,
  output [  0:0] \__po_product[30] ,
  output [  0:0] \__po_product[31] ,
  output [  0:0] \__po_product[3] ,
  output [  0:0] \__po_product[4] ,
  output [  0:0] \__po_product[5] ,
  output [  0:0] \__po_product[6] ,
  output [  0:0] \__po_product[7] ,
  output [  0:0] \__po_product[8] ,
  output [  0:0] \__po_product[9]
);
endmodule
