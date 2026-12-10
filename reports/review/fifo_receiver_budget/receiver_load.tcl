# The accepted SDC is sourced unchanged. The only new annotation is a load
# in this disposable STA process; no design/constraint files are written.
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
source "$root/scripts/fifo_async/review/pvt_ss_branched_sta.tcl"
set cap_ff $::env(FIFO_EXTERNAL_LOAD_FF)
if {![string is double -strict $cap_ff] || $cap_ff < 0} {error "Bad external load"}
set outputs [get_ports {out_data* out_valid empty in_ready full}]
if {[llength $outputs] != 36} {error "Expected 36 characterized output ports"}
# The accepted SKY130 Liberty uses pF; confirm with report_units in each log.
set cap_pf [expr {$cap_ff / 1000.0}]
set_load -pin_load $cap_pf $outputs
puts "===== RECEIVER LOAD INPUTS ====="
puts "CASE: $::env(FIFO_STA_CASE)"
puts "EXTERNAL_LOAD_FF: $cap_ff"
puts "EXTERNAL_LOAD_PF: $cap_pf"
puts "LIBERTY: $::env(FIFO_STA_LIB)"
puts "SPEF: $::env(FIFO_STA_SPEF)"
report_units
puts "===== LOADED PARASITIC ANNOTATION ====="
report_parasitic_annotation
for {set bit 0} {$bit < 32} {incr bit} {
    set name [format {out_data[%d]} $bit]
    set port [get_ports $name]
    if {[llength $port] != 1} {error "Missing payload bit: $name"}
    foreach clock {wr_clk rd_clk} {
        foreach delay {max min} {
            puts "===== LOAD_PAYLOAD $bit $clock $delay ====="
            report_checks -from [get_clocks $clock] -to $port \
                -path_delay $delay -group_count 1 -digits 6
        }
    }
}
foreach {name clock} {in_ready wr_clk full wr_clk out_valid rd_clk empty rd_clk} {
    foreach delay {max min} {
        puts "===== LOAD_CONTROL $name $clock $delay ====="
        report_checks -from [get_clocks $clock] -to [get_ports $name] \
            -path_delay $delay -group_count 1 -digits 6
    }
}
foreach clock {wr_clk rd_clk} {
    foreach delay {max min} {
        puts "===== LOAD_DOMAIN $clock $delay ====="
        report_checks -from [get_clocks $clock] -to [get_clocks $clock] \
            -path_delay $delay -group_count 1 -digits 6
    }
}
puts "===== LOADED ELECTRICAL VIOLATIONS ====="
report_check_types -max_slew -max_capacitance -violators
puts "COMPLETED: FIFO receiver load characterization"
