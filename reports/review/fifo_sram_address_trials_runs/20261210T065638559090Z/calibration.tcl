# Counterfactual detector calibration only: not an integration clock budget.
proc calibrate {} {
 global tech_lef std_lef macro_lef std_lib macro_lib mapped_v std_library_name condition_name wire_load_name macro_name pulse_supported period_supported legacy_pulse_supported test_wr_period test_rd_period propagate
 read_lef $tech_lef
 read_lef $std_lef
 read_lef $macro_lef
 read_liberty $std_lib
 read_liberty $macro_lib
 read_verilog $mapped_v
 link_design fifo_async_sram
 set_operating_conditions -library $std_library_name $condition_name
 set_wire_load_mode top
 set_wire_load_model -name $wire_load_name -library $std_library_name
 create_clock -name wr_clk -period $test_wr_period -waveform [list 0 [expr {$test_wr_period/2}]] [get_ports wr_clk]
 create_clock -name rd_clk -period $test_rd_period -waveform [list 0 [expr {$test_rd_period/2}]] [get_ports rd_clk]
 if {$propagate} {set_propagated_clock [get_clocks {wr_clk rd_clk}]}
 puts "CALIBRATION ONLY: wr=$test_wr_period rd=$test_rd_period propagated=$propagate"
 puts "===== WARMUP PATH SEARCH ====="
 report_checks -from [get_clocks rd_clk] -to [get_clocks rd_clk] -path_delay max
 puts "===== CAL PULSE ====="
 if {$pulse_supported} {report_check_types -min_pulse_width -verbose}
 if {$legacy_pulse_supported} {report_pulse_width_checks -verbose [get_pins [list "$macro_name/clk0" "$macro_name/clk1"]]}
 puts "===== CAL PERIOD ====="
 if {$period_supported} {report_check_types -min_period -verbose}
 puts "===== CAL END ====="
 puts "COMPLETED: clock detector calibration"
}
if {[catch {calibrate} message]} {puts stderr "FATAL: $message";exit 1}
