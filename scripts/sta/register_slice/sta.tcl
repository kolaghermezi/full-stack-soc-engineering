# Register Slice C0 — SKY130 pre-layout STA

set lib $::env(SKY130_LIB)

if {[info exists ::env(REGSLICE_WIDTH)]} {
    set width $::env(REGSLICE_WIDTH)
} else {
    set width 32
}

if {[info exists ::env(REGSLICE_NETLIST)]} {
    set netlist $::env(REGSLICE_NETLIST)
} else {
    set netlist "build/register_slice/c0/sky130/register_slice_w${width}.v"
}

read_liberty $lib
read_verilog $netlist
link_design register_slice

# Clock constraint
create_clock -name clk -period 10.0 [get_ports clk]

# External interface constraints
set inputs [get_ports {rst_n s_valid s_data* m_ready}]
set outputs [get_ports {s_ready m_valid m_data*}]

set_input_delay  -clock clk -max 1.0 $inputs
set_input_delay  -clock clk -min 0.0 $inputs

set_output_delay -clock clk -max 1.0 $outputs
set_output_delay -clock clk -min 0.0 $outputs

set_input_transition 0.10 $inputs
set_load 0.01 $outputs

puts "\n===== REGISTER SLICE C0 WIDTH=$width ====="

check_setup

puts "\n===== MAX DELAY PATHS ====="
report_checks -path_delay max -group_count 10

puts "\n===== MIN DELAY PATHS ====="
report_checks -path_delay min -group_count 5

puts "\n===== READY PATH ====="
report_checks \
    -from [get_ports m_ready] \
    -to [get_ports s_ready] \
    -path_delay max

puts "\n===== ELECTRICAL PATH CHARACTERIZATION ====="
report_checks -path_delay max -group_count 10 \
    -fields {capacitance slew}

puts "\n===== MAXIMUM TRANSITION VIOLATIONS ====="
report_check_types -max_transition -all_violators

puts "\n===== UNCONSTRAINED PATHS ====="
report_checks -unconstrained

puts "\n===== END STA WIDTH=$width ====="
