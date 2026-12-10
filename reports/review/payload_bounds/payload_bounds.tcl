# Reporting only. Source the unchanged accepted STA setup and constraints.
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
source "$root/scripts/fifo_async/review/pvt_ss_branched_sta.tcl"
puts "===== PAYLOAD BOUNDS INPUTS ====="
puts "CASE: $::env(FIFO_STA_CASE)"
puts "LIBERTY: $::env(FIFO_STA_LIB)"
puts "SPEF: $::env(FIFO_STA_SPEF)"
report_clock_properties [get_clocks {wr_clk rd_clk}]
# One worst path per output bit and direction. This covers all endpoint bits;
# it does not enumerate every path or establish the protocol timing bound.
for {set bit 0} {$bit < 32} {incr bit} {
    set name [format {out_data[%d]} $bit]
    set port [get_ports $name]
    if {[llength $port] != 1} {error "Expected one output bit: $name"}
    foreach clock {wr_clk rd_clk} {
        foreach delay {max min} {
            puts "===== PAYLOAD_BIT $bit CLOCK $clock DELAY $delay ====="
            report_checks -from [get_clocks $clock] -to $port \
                -path_delay $delay -group_count 1
        }
    }
}
puts "COMPLETED: FIFO payload per-bit reporting"
