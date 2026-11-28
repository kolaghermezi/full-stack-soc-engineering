# fifo_sync — Preliminary SKY130 timing constraints
# Configuration: DATA_WIDTH=32, DEPTH=16
# Clock period: 10 ns (100 MHz)

create_clock -name clk -period 10.000 [get_ports clk]

# Provisional clock uncertainty
set_clock_uncertainty -setup 0.250 [get_clocks clk]
set_clock_uncertainty -hold  0.100 [get_clocks clk]

# Provisional external interface timing budget
set_input_delay  1.000 -clock clk [get_ports {in_data* in_valid out_ready}]
set_output_delay 1.000 -clock clk [get_ports {out_data* out_valid in_ready full empty occupancy*}]

# rst_n is a synchronous reset.
# Its assertion and release require valid sampling.
# No false-path exception is applied to rst_n.
set_input_delay 1.000 -clock clk [get_ports rst_n]
