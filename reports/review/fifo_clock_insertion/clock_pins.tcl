# Reporting only; preserve the accepted design and SDC setup.
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
source "$root/scripts/fifo_async/review/pvt_ss_branched_sta.tcl"
puts "===== CLOCK PIN SURVEY INPUTS ====="
puts "CASE: $::env(FIFO_STA_CASE)"
puts "LIBERTY: $::env(FIFO_STA_LIB)"
puts "SPEF: $::env(FIFO_STA_SPEF)"
help report_path
set report_cmd ""
foreach candidate {::report_path ::sta::report_path} {
    if {[llength [info commands $candidate]] > 0} {
        set report_cmd $candidate
        break
    }
}
if {$report_cmd eq ""} {error "Installed tool has no report_path command"}
puts "CLOCK_REPORT_COMMAND: $report_cmd"
set names {}
foreach {src first second budget} $chains {
    foreach name [list $src $first $second] {lappend names $name}
}
set names [lsort -unique $names]
if {[llength $names] != 30} {error "Expected 30 distinct clock pins"}
set count 0
foreach name $names {
    foreach delay {min max} {
        puts "===== CLOCK_PIN $name $delay ====="
        # Report paths terminating at the real clock pin, not a data path
        # affected by the crossing's -ignore_clock_latency exception.
        uplevel #0 [list $report_cmd -$delay -format full_clock_expanded \
            -digits 6 "$name/CLK" rise]
        puts "===== END_CLOCK_PIN ====="
        incr count
    }
}
puts "CLOCK_PIN_REPORTS: $count"
puts "COMPLETED: FIFO clock-pin insertion survey"
