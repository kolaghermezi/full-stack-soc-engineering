# FIFO synchronous — SKY130 preliminary STA
# DATA_WIDTH=32, DEPTH=16
# Pre-placement; ideal clock and no extracted interconnect parasitics.




read_lef /pdk/tech.lef
read_lef -library /pdk/cells.lef

read_liberty /pdk/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog /work/reports/synthesis/fifo_sync/sky130_clean/w32_d16_mapped.v

link_design fifo_sync

read_sdc /work/constraints/fifo_sync/sky130_100mhz.sdc

# Preliminary input slew assumptions, in ns.
set_input_transition 0.100 [get_ports {in_data* in_valid out_ready rst_n}]

# Preliminary output load, in pF for this Liberty library.
set_load 0.005 [get_ports {out_data* out_valid in_ready full empty occupancy*}]

puts "\n===== TIMING CONSTRAINT CHECK ====="
check_setup

puts "\n===== WORST SETUP PATHS ====="
report_checks -path_delay max \
    -fields {slew cap fanout}

puts "\n===== WORST HOLD PATHS ====="
report_checks -path_delay min \
    -fields {slew cap fanout}

puts "\n===== MAXIMUM SLACK ====="
report_worst_slack -max

puts "\n===== MINIMUM SLACK ====="
report_worst_slack -min

puts "\n===== UNCONSTRAINED PATHS ====="
report_checks -unconstrained

puts "\n===== MAXIMUM SLEW / TRANSITION ====="
report_check_types -max_slew -violators

puts "\n===== MAXIMUM CAPACITANCE ====="
report_check_types -max_capacitance -violators

puts "\n===== MAXIMUM FANOUT ====="
report_check_types -max_fanout -violators
