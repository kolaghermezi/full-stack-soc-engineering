# Run from the repository root.
# Set SKY130_LIB in the shell before launching STA.

if {![info exists ::env(SKY130_LIB)]} {
    error "SKY130_LIB environment variable is required"
}

read_liberty $::env(SKY130_LIB)

read_verilog build/fifo_async/fifo_async_sky130.v
link_design fifo_async

read_sdc constraints/fifo_async/fifo_async_clocks.sdc

puts "\n=== TIMING CONSTRAINT AUDIT ==="
check_setup

puts "\n=== PRE-LAYOUT SETUP PATHS ==="
report_checks -path_delay max

puts "\n=== PRE-LAYOUT HOLD PATHS ==="
report_checks -path_delay min

puts "\n=== UNCONSTRAINED PATHS ==="
report_checks -unconstrained
