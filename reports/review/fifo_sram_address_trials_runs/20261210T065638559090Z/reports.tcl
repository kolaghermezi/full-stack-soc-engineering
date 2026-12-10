proc run_internal_diagnostic {} {
 global tech_lef std_lef macro_lef std_library_name condition_name wire_load_name all_clock_pins all_clock_pin_count std_lib macro_lib mapped_v clock_sdc crossings interstages capture_d macro_name logical_depth ignore_latency_supported units_supported pulse_supported legacy_pulse_supported period_supported slew_supported transition_supported capacitance_supported violators_supported all_violators_supported
# Inputs, clocks, matched pin lists and capability flags are supplied by run.py.
set ::file_continue_on_error 0
read_lef $tech_lef
read_lef $std_lef
read_lef $macro_lef
read_liberty $std_lib
read_liberty $macro_lib
read_verilog $mapped_v
link_design fifo_async_sram
set_operating_conditions -library $std_library_name $condition_name
puts "MODEL_SELECTED: $std_library_name/$condition_name"
set_wire_load_mode top
set_wire_load_model -name $wire_load_name -library $std_library_name
puts "WIRE_MODEL_SELECTED: $wire_load_name"
source $clock_sdc

proc pins_exact {names expected} {
 set pins [get_pins $names]
 if {[llength $pins] != $expected} {error "Pin count mismatch: expected $expected, names=$names, got=[llength $pins]"}
 return $pins
}
foreach crossing $crossings {
 lassign $crossing label source sink budget
 set sp [pins_exact [list $source] 1]
 set dp [pins_exact [list $sink] 1]
 if {$ignore_latency_supported} {
  set_max_delay $budget -ignore_clock_latency -from $sp -to $dp
 } else {
  # This diagnostic has ideal clocks and zero clock-network latency.
  set_max_delay $budget -from $sp -to $dp
 }
 set_false_path -hold -from $sp -to $dp
}
puts "===== MODEL ====="
puts "DEPTH: $logical_depth"
puts "STD LIBERTY: $std_lib"
puts "MACRO LIBERTY: $macro_lib"
puts "MAPPED NETLIST: $mapped_v"
puts "Diagnostic: TT library tables, ideal clocks, explicit library wire-load estimate. No extraction."
puts "No external input/output timing, output load, uncertainty or jitter budgets applied."
puts "Crossing max budgets use preliminary source clock periods; crossing hold is excepted."
puts "Clock root slew is tool-default ideal, not an integration guarantee."
if {$units_supported} {report_units}
puts "===== CHECK SETUP AND COVERAGE ====="
check_setup -verbose

set read_sources [pins_exact [list "$macro_name/dout1*"] 32]
for {set bit 0} {$bit < 32} {incr bit} {
 set capture [pins_exact [list [lindex $capture_d $bit]] 1]
 foreach delay {max min} {
  puts "===== CASE read_return bit=$bit delay=$delay ====="
  report_checks -from $read_sources -to $capture -path_delay $delay -group_count 1 -endpoint_count 1 -digits 5
  puts "===== END CASE ====="
 }
}
foreach crossing $crossings {
 lassign $crossing label source sink budget
 puts "===== CASE crossing $label delay=max ====="
 report_checks -from [pins_exact [list $source] 1] -to [pins_exact [list $sink] 1] -path_delay max -group_count 1 -endpoint_count 1 -digits 5
 puts "===== END CASE ====="
}
foreach path $interstages {
 lassign $path label source sink
 foreach delay {max min} {
  puts "===== CASE interstage $label delay=$delay ====="
  report_checks -from [pins_exact [list $source] 1] -to [pins_exact [list $sink] 1] -path_delay $delay -group_count 1 -endpoint_count 1 -digits 5
  puts "===== END CASE ====="
 }
}
foreach port {addr0 addr1} clock {wr_clk rd_clk} {
 set endpoints [get_pins [list "$macro_name/$port*"]]
 if {[llength $endpoints] != 8} {error "Macro address pin coverage mismatch"}
 foreach delay {max min} {
  puts "===== CASE macro_address $port delay=$delay ====="
  report_checks -from [get_clocks $clock] -to $endpoints -path_delay $delay -group_count 1 -endpoint_count 1 -digits 5
  puts "===== END CASE ====="
 }
}
foreach clock {wr_clk rd_clk} {
 foreach delay {max min} {
  puts "===== CASE local $clock delay=$delay ====="
  report_checks -from [get_clocks $clock] -to [get_clocks $clock] -path_delay $delay -group_count 1 -endpoint_count 1 -digits 5
  puts "===== END CASE ====="
 }
}
puts "===== CLOCK PULSE WIDTH ====="
if {$pulse_supported} {
 report_check_types -min_pulse_width -verbose
} elseif {$legacy_pulse_supported} {
 report_pulse_width_checks
} else {puts "UNSUPPORTED: pulse-width reporting; remains open"}
puts "===== DETAILED CLOCK PULSE WIDTH ====="
if {$legacy_pulse_supported} {
 report_pulse_width_checks -verbose [pins_exact $all_clock_pins $all_clock_pin_count]
} else {puts "UNSUPPORTED: legacy detailed pulse-width report; inspect the type report"}
puts "===== CLOCK MINIMUM PERIOD ====="
if {$period_supported} {report_check_types -min_period -verbose} else {puts "UNSUPPORTED: minimum-period reporting; remains open"}
puts "===== ELECTRICAL VIOLATIONS ====="
set electrical_flags {}
if {$slew_supported} {
 lappend electrical_flags -max_slew
} elseif {$transition_supported} {
 lappend electrical_flags -max_transition
} else {puts "UNSUPPORTED: max slew/transition reporting"}
if {$capacitance_supported} {
 lappend electrical_flags -max_capacitance
} else {puts "UNSUPPORTED: max capacitance reporting; remains open"}
if {[llength $electrical_flags] > 0} {
 if {$violators_supported} {
  lappend electrical_flags -violators
 } elseif {$all_violators_supported} {lappend electrical_flags -all_violators}
 eval [linsert $electrical_flags 0 report_check_types]
}
puts "COMPLETED: SRAM TT internal timing diagnostic depth=$logical_depth"

}
if {[catch {run_internal_diagnostic} message]} {
 puts stderr "FATAL: $message"
 exit 1
}
