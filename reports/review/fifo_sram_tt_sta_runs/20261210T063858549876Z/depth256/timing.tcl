set logical_depth 256
set std_lib {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/lib/sky130_hd_tt_filtered.lib}
set macro_lib {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/lib/sky130_sram_1kbyte_1rw1r_32x256_8_TT_1p8V_25C.lib}
set mapped_v {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/depth256/fifo_async_sram_sta.v}
set clock_sdc {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/reference_clocks.sdc}
set macro_name {u_storage.u_mem}
set std_library_name {sky130_fd_sc_hd__tt_025C_1v80}
set condition_name {tt_025C_1v80}
set wire_load_name {Small}
set all_clock_pins [list {$auto$ff.cc:266:slice$264/CLK} {$auto$ff.cc:266:slice$265/CLK} {$auto$ff.cc:266:slice$266/CLK} {$auto$ff.cc:266:slice$349/CLK} {$auto$ff.cc:266:slice$350/CLK} {$auto$ff.cc:266:slice$351/CLK} {$auto$ff.cc:266:slice$352/CLK} {$auto$ff.cc:266:slice$353/CLK} {$auto$ff.cc:266:slice$354/CLK} {$auto$ff.cc:266:slice$355/CLK} {$auto$ff.cc:266:slice$356/CLK} {$auto$ff.cc:266:slice$358/CLK} {$auto$ff.cc:266:slice$359/CLK} {$auto$ff.cc:266:slice$360/CLK} {$auto$ff.cc:266:slice$361/CLK} {$auto$ff.cc:266:slice$362/CLK} {$auto$ff.cc:266:slice$363/CLK} {$auto$ff.cc:266:slice$364/CLK} {$auto$ff.cc:266:slice$365/CLK} {$auto$ff.cc:266:slice$366/CLK} {$auto$ff.cc:266:slice$367/CLK} {$auto$ff.cc:266:slice$368/CLK} {$auto$ff.cc:266:slice$369/CLK} {$auto$ff.cc:266:slice$370/CLK} {$auto$ff.cc:266:slice$371/CLK} {$auto$ff.cc:266:slice$372/CLK} {$auto$ff.cc:266:slice$373/CLK} {$auto$ff.cc:266:slice$374/CLK} {$auto$ff.cc:266:slice$375/CLK} {$auto$ff.cc:266:slice$376/CLK} {$auto$ff.cc:266:slice$377/CLK} {$auto$ff.cc:266:slice$378/CLK} {$auto$ff.cc:266:slice$379/CLK} {$auto$ff.cc:266:slice$380/CLK} {$auto$ff.cc:266:slice$381/CLK} {$auto$ff.cc:266:slice$382/CLK} {$auto$ff.cc:266:slice$383/CLK} {$auto$ff.cc:266:slice$384/CLK} {$auto$ff.cc:266:slice$385/CLK} {$auto$ff.cc:266:slice$386/CLK} {$auto$ff.cc:266:slice$387/CLK} {$auto$ff.cc:266:slice$388/CLK} {$auto$ff.cc:266:slice$389/CLK} {$auto$ff.cc:266:slice$390/CLK} {$auto$ff.cc:266:slice$391/CLK} {$auto$ff.cc:266:slice$392/CLK} {$auto$ff.cc:266:slice$393/CLK} {$auto$ff.cc:266:slice$394/CLK} {$auto$ff.cc:266:slice$395/CLK} {$auto$ff.cc:266:slice$396/CLK} {$auto$ff.cc:266:slice$397/CLK} {$auto$ff.cc:266:slice$398/CLK} {$auto$ff.cc:266:slice$399/CLK} {$auto$ff.cc:266:slice$400/CLK} {$auto$ff.cc:266:slice$401/CLK} {$auto$ff.cc:266:slice$402/CLK} {$auto$ff.cc:266:slice$403/CLK} {$auto$ff.cc:266:slice$404/CLK} {$auto$ff.cc:266:slice$405/CLK} {$auto$ff.cc:266:slice$406/CLK} {$auto$ff.cc:266:slice$407/CLK} {$auto$ff.cc:266:slice$408/CLK} {$auto$ff.cc:266:slice$409/CLK} {$auto$ff.cc:266:slice$410/CLK} {$auto$ff.cc:266:slice$411/CLK} {$auto$ff.cc:266:slice$412/CLK} {$auto$ff.cc:266:slice$413/CLK} {$auto$ff.cc:266:slice$414/CLK} {$auto$ff.cc:266:slice$415/CLK} {$auto$ff.cc:266:slice$416/CLK} {$auto$ff.cc:266:slice$417/CLK} {$auto$ff.cc:266:slice$418/CLK} {$auto$ff.cc:266:slice$419/CLK} {$auto$ff.cc:266:slice$420/CLK} {$auto$ff.cc:266:slice$438/CLK} {$auto$ff.cc:266:slice$440/CLK} {$auto$ff.cc:266:slice$441/CLK} {$auto$ff.cc:266:slice$442/CLK} {$auto$ff.cc:266:slice$443/CLK} {$auto$ff.cc:266:slice$444/CLK} {$auto$ff.cc:266:slice$445/CLK} {$auto$ff.cc:266:slice$446/CLK} {$auto$ff.cc:266:slice$447/CLK} {$auto$ff.cc:266:slice$448/CLK} {$auto$ff.cc:266:slice$449/CLK} {$auto$ff.cc:266:slice$450/CLK} {$auto$ff.cc:266:slice$451/CLK} {$auto$ff.cc:266:slice$452/CLK} {$auto$ff.cc:266:slice$453/CLK} {$auto$ff.cc:266:slice$454/CLK} {$auto$ff.cc:266:slice$455/CLK} {$auto$ff.cc:266:slice$456/CLK} {$auto$ff.cc:266:slice$457/CLK} {$auto$ff.cc:266:slice$458/CLK} {$auto$ff.cc:266:slice$459/CLK} {$auto$ff.cc:266:slice$460/CLK} {$auto$ff.cc:266:slice$461/CLK} {$auto$ff.cc:266:slice$462/CLK} {$auto$ff.cc:266:slice$463/CLK} {$auto$ff.cc:266:slice$464/CLK} {$auto$ff.cc:266:slice$465/CLK} {$auto$ff.cc:266:slice$466/CLK} {$auto$ff.cc:266:slice$467/CLK} {$auto$ff.cc:266:slice$468/CLK} {$auto$ff.cc:266:slice$469/CLK} {$auto$ff.cc:266:slice$470/CLK} {$auto$ff.cc:266:slice$471/CLK} {u_storage.u_mem/clk0} {u_storage.u_mem/clk1}]
set all_clock_pin_count 109
set tech_lef {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/lef/tech_lef.lef}
set std_lef {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/lef/std_lef.lef}
set macro_lef {/home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc/reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z/lef/macro_lef.lef}
set slew_supported 1
set transition_supported 0
set capacitance_supported 1
set violators_supported 1
set all_violators_supported 0
set pulse_supported 1
set period_supported 1
set legacy_pulse_supported 1
set units_supported 1
set ignore_latency_supported 1
set capture_d [list {$auto$ff.cc:266:slice$440/D} {$auto$ff.cc:266:slice$441/D} {$auto$ff.cc:266:slice$442/D} {$auto$ff.cc:266:slice$443/D} {$auto$ff.cc:266:slice$444/D} {$auto$ff.cc:266:slice$445/D} {$auto$ff.cc:266:slice$446/D} {$auto$ff.cc:266:slice$447/D} {$auto$ff.cc:266:slice$448/D} {$auto$ff.cc:266:slice$449/D} {$auto$ff.cc:266:slice$450/D} {$auto$ff.cc:266:slice$451/D} {$auto$ff.cc:266:slice$452/D} {$auto$ff.cc:266:slice$453/D} {$auto$ff.cc:266:slice$454/D} {$auto$ff.cc:266:slice$455/D} {$auto$ff.cc:266:slice$456/D} {$auto$ff.cc:266:slice$457/D} {$auto$ff.cc:266:slice$458/D} {$auto$ff.cc:266:slice$459/D} {$auto$ff.cc:266:slice$460/D} {$auto$ff.cc:266:slice$461/D} {$auto$ff.cc:266:slice$462/D} {$auto$ff.cc:266:slice$463/D} {$auto$ff.cc:266:slice$464/D} {$auto$ff.cc:266:slice$465/D} {$auto$ff.cc:266:slice$466/D} {$auto$ff.cc:266:slice$467/D} {$auto$ff.cc:266:slice$468/D} {$auto$ff.cc:266:slice$469/D} {$auto$ff.cc:266:slice$470/D} {$auto$ff.cc:266:slice$471/D}]
set crossings [list [list {wr2rd_0} {$auto$ff.cc:266:slice$394/Q} {$auto$ff.cc:266:slice$367/D} {10.0}] [list {wr2rd_1} {$auto$ff.cc:266:slice$395/Q} {$auto$ff.cc:266:slice$368/D} {10.0}] [list {wr2rd_2} {$auto$ff.cc:266:slice$396/Q} {$auto$ff.cc:266:slice$369/D} {10.0}] [list {wr2rd_3} {$auto$ff.cc:266:slice$397/Q} {$auto$ff.cc:266:slice$370/D} {10.0}] [list {wr2rd_4} {$auto$ff.cc:266:slice$398/Q} {$auto$ff.cc:266:slice$371/D} {10.0}] [list {wr2rd_5} {$auto$ff.cc:266:slice$399/Q} {$auto$ff.cc:266:slice$372/D} {10.0}] [list {wr2rd_6} {$auto$ff.cc:266:slice$400/Q} {$auto$ff.cc:266:slice$373/D} {10.0}] [list {wr2rd_7} {$auto$ff.cc:266:slice$401/Q} {$auto$ff.cc:266:slice$374/D} {10.0}] [list {wr2rd_8} {$auto$ff.cc:266:slice$402/Q} {$auto$ff.cc:266:slice$375/D} {10.0}] [list {rd2wr_0} {$auto$ff.cc:266:slice$358/Q} {$auto$ff.cc:266:slice$403/D} {14.0}] [list {rd2wr_1} {$auto$ff.cc:266:slice$359/Q} {$auto$ff.cc:266:slice$404/D} {14.0}] [list {rd2wr_2} {$auto$ff.cc:266:slice$360/Q} {$auto$ff.cc:266:slice$405/D} {14.0}] [list {rd2wr_3} {$auto$ff.cc:266:slice$361/Q} {$auto$ff.cc:266:slice$406/D} {14.0}] [list {rd2wr_4} {$auto$ff.cc:266:slice$362/Q} {$auto$ff.cc:266:slice$407/D} {14.0}] [list {rd2wr_5} {$auto$ff.cc:266:slice$363/Q} {$auto$ff.cc:266:slice$408/D} {14.0}] [list {rd2wr_6} {$auto$ff.cc:266:slice$364/Q} {$auto$ff.cc:266:slice$409/D} {14.0}] [list {rd2wr_7} {$auto$ff.cc:266:slice$365/Q} {$auto$ff.cc:266:slice$410/D} {14.0}] [list {rd2wr_8} {$auto$ff.cc:266:slice$366/Q} {$auto$ff.cc:266:slice$411/D} {14.0}]]
set interstages [list [list {wr2rd_0} {$auto$ff.cc:266:slice$367/Q} {$auto$ff.cc:266:slice$376/D}] [list {wr2rd_1} {$auto$ff.cc:266:slice$368/Q} {$auto$ff.cc:266:slice$377/D}] [list {wr2rd_2} {$auto$ff.cc:266:slice$369/Q} {$auto$ff.cc:266:slice$378/D}] [list {wr2rd_3} {$auto$ff.cc:266:slice$370/Q} {$auto$ff.cc:266:slice$379/D}] [list {wr2rd_4} {$auto$ff.cc:266:slice$371/Q} {$auto$ff.cc:266:slice$380/D}] [list {wr2rd_5} {$auto$ff.cc:266:slice$372/Q} {$auto$ff.cc:266:slice$381/D}] [list {wr2rd_6} {$auto$ff.cc:266:slice$373/Q} {$auto$ff.cc:266:slice$382/D}] [list {wr2rd_7} {$auto$ff.cc:266:slice$374/Q} {$auto$ff.cc:266:slice$383/D}] [list {wr2rd_8} {$auto$ff.cc:266:slice$375/Q} {$auto$ff.cc:266:slice$384/D}] [list {rd2wr_0} {$auto$ff.cc:266:slice$403/Q} {$auto$ff.cc:266:slice$412/D}] [list {rd2wr_1} {$auto$ff.cc:266:slice$404/Q} {$auto$ff.cc:266:slice$413/D}] [list {rd2wr_2} {$auto$ff.cc:266:slice$405/Q} {$auto$ff.cc:266:slice$414/D}] [list {rd2wr_3} {$auto$ff.cc:266:slice$406/Q} {$auto$ff.cc:266:slice$415/D}] [list {rd2wr_4} {$auto$ff.cc:266:slice$407/Q} {$auto$ff.cc:266:slice$416/D}] [list {rd2wr_5} {$auto$ff.cc:266:slice$408/Q} {$auto$ff.cc:266:slice$417/D}] [list {rd2wr_6} {$auto$ff.cc:266:slice$409/Q} {$auto$ff.cc:266:slice$418/D}] [list {rd2wr_7} {$auto$ff.cc:266:slice$410/Q} {$auto$ff.cc:266:slice$419/D}] [list {rd2wr_8} {$auto$ff.cc:266:slice$411/Q} {$auto$ff.cc:266:slice$420/D}]]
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
