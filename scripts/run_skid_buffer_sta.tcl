set lib_path $::env(SKY130_LIB)
set netlist_path $::env(SKID_NETLIST)

puts "===== LIBRARY ====="
puts $lib_path

puts "===== NETLIST ====="
puts $netlist_path

read_liberty $lib_path
read_verilog $netlist_path
link_design skid_buffer

read_sdc constraints/skid_buffer/prelayout.sdc

puts "\n===== TIMING CONSTRAINT CHECK ====="
check_setup -verbose

puts "\n===== WORST SETUP PATH ====="
report_checks -path_delay max -fields {slew cap fanout}

puts "\n===== WORST HOLD PATH ====="
report_checks -path_delay min -fields {slew cap fanout}

puts "\n===== UNCONSTRAINED PATH AUDIT ====="
report_checks -unconstrained


puts "\n===== AVAILABLE CONSTRAINT VIOLATIONS ====="


puts "\n===== MAXIMUM TRANSITION VIOLATIONS ====="
report_check_types -max_transition -all_violators

puts "\n===== ALL SUPPORTED TIMING CHECK VIOLATIONS ====="
report_check_types -all_violators


puts "\n===== TIMING ANALYSIS COMPLETE ====="
