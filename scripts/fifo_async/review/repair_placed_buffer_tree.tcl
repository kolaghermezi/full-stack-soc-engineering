
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
read_db "$root/build/fifo_async/review/placement/fifo_async_placed.odb"
read_liberty $::env(SKY130_LIB)
read_sdc "$root/constraints/fifo_async/fifo_async_pre_sta.sdc"
set chains {
    $auto$ff.cc:266:slice$637 $auto$ff.cc:266:slice$1170 $auto$ff.cc:266:slice$904 10.0
    $auto$ff.cc:266:slice$638 $auto$ff.cc:266:slice$1171 $auto$ff.cc:266:slice$905 10.0
    $auto$ff.cc:266:slice$639 $auto$ff.cc:266:slice$1172 $auto$ff.cc:266:slice$906 10.0
    $auto$ff.cc:266:slice$640 $auto$ff.cc:266:slice$1173 $auto$ff.cc:266:slice$907 10.0
    $auto$ff.cc:266:slice$641 $auto$ff.cc:266:slice$1174 $auto$ff.cc:266:slice$908 10.0
    $auto$ff.cc:266:slice$567 $auto$ff.cc:266:slice$1190 $auto$ff.cc:266:slice$1180 14.0
    $auto$ff.cc:266:slice$568 $auto$ff.cc:266:slice$1191 $auto$ff.cc:266:slice$1181 14.0
    $auto$ff.cc:266:slice$569 $auto$ff.cc:266:slice$1192 $auto$ff.cc:266:slice$1182 14.0
    $auto$ff.cc:266:slice$570 $auto$ff.cc:266:slice$1193 $auto$ff.cc:266:slice$1183 14.0
    $auto$ff.cc:266:slice$571 $auto$ff.cc:266:slice$1194 $auto$ff.cc:266:slice$1184 14.0
}

foreach {src first second budget} $chains {
    foreach cell [list $src $first $second] {
        if {[llength [get_cells $cell]] != 1} {
            error "Expected exactly one cell: $cell"
        }
    }
    set_max_delay $budget -ignore_clock_latency \
        -from [get_cells $src] -to [get_cells $first]
    set_false_path -hold \
        -from [get_cells $src] -to [get_cells $first]
}


set build "$root/build/fifo_async/review/placement_repaired"
set reports "$root/reports/timing/fifo_async_review/placement_repaired"
file mkdir $build $reports

set block [ord::get_db_block]
if {[llength [$block getInsts]] != 1403} {
    error "Expected the original 1403-cell placed candidate"
}
set originals {}
foreach inst [$block getInsts] {
    lappend originals [$inst getName]
}

set sync {}
foreach {src first second budget} $chains {
    lappend sync $first $second
}
set sync [lsort -unique $sync]
if {[llength $sync] != 20} {
    error "Expected 20 synchronizer cells"
}

proc sync_signature {block names} {
    set result {}
    foreach name $names {
        set inst [$block findInst $name]
        if {$inst eq "NULL"} {
            error "Missing synchronizer: $name"
        }
        set master [$inst getMaster]
        set connections {}
        foreach pin [$inst getITerms] {
            set terminal [$pin getMTerm]
            set net [$pin getNet]
            set netname "<unconnected>"
            if {$net ne "NULL"} {
                set netname [$net getName]
            }
            lappend connections [list [$terminal getName] $netname]
        }
        lappend result [list $name [$master getName] [lsort $connections]]
    }
    return [lsort $result]
}

set before [sync_signature $block $sync]
foreach name $sync {
    set_dont_touch [get_cells $name]
}

# Apply the same PDK cell exclusions used for restricted synthesis.
set handle [open "$root/reports/synthesis/fifo_async_review/excluded.cells" r]
set excluded [split [string trim [read $handle]] "\n"]
close $handle
set_dont_use $excluded

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met5
estimate_parasitics -placement

puts "===== PLACEMENT-AWARE ELECTRICAL REPAIR ====="
repair_design -slew_margin 20 -cap_margin 20 -max_utilization 60
detailed_placement
check_placement -verbose

puts "===== PRESERVATION AUDIT ====="
if {[sync_signature $block $sync] ne $before} {
    error "Synchronizer cell types or pin connections changed"
}
foreach name $originals {
    if {[$block findInst $name] eq "NULL"} {
        error "Original instance removed: $name"
    }
}
foreach inst [$block getInsts] {
    if {![$inst isPlaced]} {
        error "Unplaced instance: [$inst getName]"
    }
    set master [$inst getMaster]
    if {[lsearch -exact $excluded [$master getName]] >= 0} {
        error "Excluded cell used: [$master getName]"
    }
}
puts "Synchronizer cells, types and pin connections preserved: 20"
puts "Original instances retained: 1403"
puts "Final instance count: [llength [$block getInsts]]"
puts "===== PLACEMENT PARASITIC ESTIMATE ====="
set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met5
estimate_parasitics -placement
check_setup -verbose

foreach {src first second budget} $chains {
    puts "===== PATH crossing $src $first max ====="
    report_checks -from [get_cells $src] -to [get_cells $first] \
        -path_delay max
    foreach delay {max min} {
        puts "===== PATH interstage $first $second $delay ====="
        report_checks -from [get_cells $first] -to [get_cells $second] \
            -path_delay $delay
    }
}

puts "===== LOCAL DOMAIN TIMING ====="
foreach clock {wr_clk rd_clk} {
    foreach delay {max min} {
        puts "Domain $clock / $delay"
        report_checks -from [get_clocks $clock] \
            -to [get_clocks $clock] -path_delay $delay
    }
}

puts "===== PLACEMENT ELECTRICAL VIOLATIONS ====="
report_check_types -max_slew -max_capacitance -violators

write_db "$build/fifo_async_repaired.odb"
write_def "$build/fifo_async_repaired.def"
write_verilog "$build/fifo_async_repaired.v"

puts "COMPLETED: FIFO placement repair audit"
