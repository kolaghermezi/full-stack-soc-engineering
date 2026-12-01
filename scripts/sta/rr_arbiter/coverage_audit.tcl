# Timing coverage audit for SKY130 rr_arbiter.
# Uses OpenSTA 2.0.17-compatible commands.

source scripts/sta/rr_arbiter/sta.tcl

puts "\n====================================="
puts "RR ARBITER TIMING COVERAGE AUDIT"
puts "====================================="

puts "\n===== MISSING INPUT DELAYS ====="
check_setup -no_input_delay

puts "\n===== MISSING OUTPUT DELAYS ====="
check_setup -no_output_delay

puts "\n===== MISSING CLOCKS ====="
check_setup -no_clock

puts "\n===== UNCONSTRAINED ENDPOINTS ====="
check_setup -unconstrained_endpoints

puts "\n===== MULTIPLE CLOCK CHECK ====="
check_setup -multiple_clock

puts "\n===== TIMING LOOPS ====="
check_setup -loops

puts "\n===== COMPLETE SETUP AUDIT ====="
check_setup -verbose

puts "\n===== AUDIT COMPLETE ====="
