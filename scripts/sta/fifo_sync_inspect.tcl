read_lef /pdk/tech.lef
read_lef -library /pdk/cells.lef
read_liberty /pdk/sky130_fd_sc_hd__tt_025C_1v80.lib

read_verilog /work/reports/synthesis/fifo_sync/sky130_clean/w32_d16_mapped.v
link_design fifo_sync
read_sdc /work/constraints/fifo_sync/sky130_100mhz.sdc

puts "\n===== CRITICAL LAUNCH REGISTER ====="

set launch [get_cells _1019_]

puts "Matching instances: [get_full_name $launch]"

puts "\n===== TIMING PATH ====="

report_checks -path_delay max \
    -fields {slew cap fanout}
