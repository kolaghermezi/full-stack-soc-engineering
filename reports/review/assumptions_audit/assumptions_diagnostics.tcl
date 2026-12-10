# Diagnostic only: reuse the accepted constraints and SPEF; do not alter them.
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
source "$root/scripts/fifo_async/review/pvt_ss_branched_sta.tcl"

puts "===== ASSUMPTIONS AUDIT: MODEL AND UNITS ====="
puts "CASE: $::env(FIFO_STA_CASE)"
puts "LIBERTY: $::env(FIFO_STA_LIB)"
puts "SPEF: $::env(FIFO_STA_SPEF)"
if {[llength [info commands report_units]]} {report_units}
puts "The following reports retain the original 2.0 input/output delay model."
puts "They do not supply missing integration budgets or metastability parameters."

puts "===== GLOBAL SETUP AND HOLD PATH REVIEW ====="
foreach delay {max min} {
    puts "GLOBAL path_delay=$delay (up to 20 per path group)"
    report_checks -path_delay $delay -group_count 20
}

puts "===== CROSS-DOMAIN PATH REVIEW ====="
foreach {launch capture} {wr_clk rd_clk rd_clk wr_clk} {
    foreach delay {max min} {
        puts "CROSS_DOMAIN $launch -> $capture path_delay=$delay"
        report_checks -from [get_clocks $launch] -to [get_clocks $capture] \
            -path_delay $delay -group_count 20
    }
}

puts "===== RESET INPUT SETUP AND HOLD PATHS ====="
foreach {reset clock} {wr_rst_n wr_clk rd_rst_n rd_clk} {
    foreach delay {max min} {
        puts "RESET $reset -> $clock path_delay=$delay"
        report_checks -from [get_ports $reset] -to [get_clocks $clock] \
            -path_delay $delay -group_count 5
    }
}

puts "===== INPUT INTERFACE SETUP AND HOLD PATHS ====="
foreach {ports clock} {{in_valid in_data*} wr_clk {out_ready} rd_clk} {
    foreach delay {max min} {
        puts "INPUT $ports -> $clock path_delay=$delay"
        report_checks -from [get_ports $ports] -to [get_clocks $clock] \
            -path_delay $delay -group_count 10
    }
}

puts "===== OUTPUT INTERFACE SETUP AND HOLD PATHS ====="
foreach {clock ports} {wr_clk {in_ready full} rd_clk {out_valid out_data* empty}} {
    foreach delay {max min} {
        puts "OUTPUT $clock -> $ports path_delay=$delay"
        report_checks -from [get_clocks $clock] -to [get_ports $ports] \
            -path_delay $delay -group_count 10
    }
}

puts "===== PAYLOAD MEMORY TO OUTPUT: PROTOCOL REVIEW ====="
puts "Payload flops use wr_clk; output capture reference is rd_clk."
puts "A reported violation here requires protocol/timing classification."
foreach delay {max min} {
    report_checks -from [get_clocks wr_clk] -to [get_ports {out_data*}] \
        -path_delay $delay -group_count 20
}

puts "===== CONSTRAINT COVERAGE ====="
check_setup -verbose
# -unconstrained includes unconstrained paths in addition to constrained paths.
# This is not a report containing only unconstrained paths.
foreach delay {max min} {
    report_checks -unconstrained -path_delay $delay -group_count 10
}

puts "===== COMMAND CAPABILITY CHECKS ====="
help set_bus_skew
help report_bus_skew
help report_clock_properties
puts "Missing-command warnings in this section indicate unavailable features."
puts "COMPLETED: FIFO assumptions diagnostic"
