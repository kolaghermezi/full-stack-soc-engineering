# SKY130 HD pre-layout STA
# Compatible with older OpenSTA versions.

foreach name {SKY130_LIB RR_NETLIST} {
    if {![info exists ::env($name)]} {
        error "Missing environment variable: $name"
    }
}

read_liberty $::env(SKY130_LIB)
read_verilog $::env(RR_NETLIST)
link_design rr_arbiter

# Timing assumptions
create_clock -name clk -period 10.0 [get_ports clk]

set data_inputs [get_ports {rst_n advance req*}]
set data_outputs [get_ports {grant*}]

set_input_delay -max 1.0 -clock clk $data_inputs
set_input_delay -min 0.0 -clock clk $data_inputs

set_input_transition 0.10 $data_inputs

set_output_delay -max 1.0 -clock clk $data_outputs
set_output_delay -min 0.0 -clock clk $data_outputs

set_load 0.01 $data_outputs

puts "\n====================================="
puts "RR ARBITER - SKY130 PRE-LAYOUT STA"
puts "====================================="
puts "Clock: 10 ns, ideal"
puts "Input delay: min=0, max=1 ns"
puts "Output delay: min=0, max=1 ns"
puts "Output load: 0.01 pF"
puts "No extracted interconnect parasitics"

puts "\n===== MAX DELAY / SETUP ====="
report_checks -path_delay max

puts "\n===== MIN DELAY / HOLD ====="
report_checks -path_delay min

puts "\n===== UNCONSTRAINED PATH CHECK ====="
report_checks -unconstrained

puts "\n===== STA COMPLETE ====="
