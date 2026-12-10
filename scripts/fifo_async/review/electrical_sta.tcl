set root $::env(FIFO_REVIEW_ROOT)
read_liberty $::env(SKY130_LIB)
read_verilog "$root/build/fifo_async/fifo_async_sky130.v"
link_design fifo_async

read_sdc "$root/constraints/fifo_async/fifo_async_pre_sta.sdc"
read_sdc "$root/constraints/fifo_async/fifo_async_cdc_mapped.sdc"

puts "===== MAXIMUM TRANSITION VIOLATIONS ====="
report_check_types -max_transition -all_violators -verbose
puts "===== CAPACITANCE REPORT CAPABILITIES ====="
help *capacitance*
puts "COMPLETED: FIFO pre-layout transition audit"
