# Read-only timing/connectivity survey. No timing exceptions are added or removed.
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
source "$root/scripts/fifo_async/review/pvt_ss_branched_sta.tcl"
puts "===== PHYSICAL CDC INPUTS ====="
puts "CASE: $::env(FIFO_STA_CASE)"
puts "LIBERTY: $::env(FIFO_STA_LIB)"
puts "SPEF: $::env(FIFO_STA_SPEF)"
report_units
report_clock_properties [get_clocks {wr_clk rd_clk}]
puts "===== REPORT COMMAND CAPABILITIES ====="
help report_checks
help report_clock_properties
puts "===== CLOCK LATENCY SURVEY ====="
if {[llength [info commands report_clock_latency]] > 0} {
    if {[catch {report_clock_latency} message]} {
        puts "CLOCK_LATENCY_UNAVAILABLE: $message"
    } else {
        puts "CLOCK_LATENCY_REPORTED"
    }
} else {
    puts "CLOCK_LATENCY_UNAVAILABLE: command not installed"
}
set block [ord::get_db_block]
set dbu [$block getDbUnitsPerMicron]
proc dump_net {net prefix} {
    if {$net eq "NULL"} {error "Unconnected audited net"}
    puts "$prefix NET [$net getName]"
    foreach pin [$net getITerms] {
        set inst [$pin getInst]
        set term [$pin getMTerm]
        puts "$prefix PIN [$inst getName]/[$term getName] [[$inst getMaster] getName] [$term getIoType]"
    }
    foreach port [$net getBTerms] {
        puts "$prefix PORT [$port getName] [$port getIoType]"
    }
}
proc trace_data {net depth seen} {
    if {$net eq "NULL"} {error "Unconnected audited path"}
    set name [$net getName]
    if {$name in $seen} {return}
    lappend seen $name
    dump_net $net "TRACE $depth"
    if {$depth >= 8} {puts "TRACE TRUNCATED $name"; return}
    foreach pin [$net getITerms] {
        if {[[$pin getMTerm] getIoType] ne "OUTPUT"} {continue}
        set inst [$pin getInst]
        if {[$inst findITerm CLK] ne "NULL"} {continue}
        foreach input [$inst getITerms] {
            if {[[$input getMTerm] getIoType] eq "INPUT"} {
                trace_data [$input getNet] [expr {$depth+1}] $seen
            }
        }
    }
}
set index 0
foreach {src first second budget} $chains {
    puts "===== CDC_STRUCTURE $index ====="
    puts "CHAIN $src $first $second $budget"
    foreach name [list $src $first $second] {
        set inst [$block findInst $name]
        if {$inst eq "NULL"} {error "Missing audited register: $name"}
        lassign [$inst getLocation] x y
        puts "REGISTER $name [[$inst getMaster] getName] [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]"
        foreach pin {D Q CLK} {
            set term [$inst findITerm $pin]
            if {$term eq "NULL"} {error "Missing $name/$pin"}
            dump_net [$term getNet] "REGISTER_NET $name/$pin"
        }
    }
    trace_data [[[$block findInst $second] findITerm D] getNet] 0 {}
    puts "===== CDC_CROSS $index max ====="
    report_checks -from [get_cells $src] -to [get_cells $first] \
        -path_delay max -group_count 1 -format full_clock_expanded -digits 6
    foreach delay {max min} {
        puts "===== CDC_INTERSTAGE $index $delay ====="
        report_checks -from [get_cells $first] -to [get_cells $second] \
            -path_delay $delay -group_count 1 -format full_clock_expanded -digits 6
    }
    incr index
}
if {$index != 10} {error "Expected 10 synchronizer chains"}
puts "COMPLETED: FIFO physical CDC read-only survey"
