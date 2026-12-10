
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
read_db "$root/build/fifo_async/review/cts_ss_repaired/fifo_async_cts_ss_repaired.odb"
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




set build "$root/build/fifo_async/review/cts_ss_branched"
set reports "$root/reports/timing/fifo_async_review/cts_ss_branched"
file mkdir $build $reports

# Include every instance pin, including CLK, and every top-level port.
proc connectivity_signature {block} {
    set result {}
    foreach inst [$block getInsts] {
        set pins {}
        foreach pin [$inst getITerms] {
            set net [$pin getNet]
            set net_name "<unconnected>"
            if {$net ne "NULL"} {set net_name [$net getName]}
            lappend pins [list [[$pin getMTerm] getName] $net_name]
        }
        lappend result [list instance [$inst getName] \
            [[$inst getMaster] getName] [lsort $pins]]
    }
    foreach port [$block getBTerms] {
        set net [$port getNet]
        set net_name "<unconnected>"
        if {$net ne "NULL"} {set net_name [$net getName]}
        lappend result [list port [$port getName] $net_name]
    }
    return [lsort $result]
}

set block [ord::get_db_block]
if {[llength [$block getInsts]] != 1496} {
    error "Expected 1496 instances in the CTS checkpoint"
}

set registers 0
foreach inst [$block getInsts] {
    if {![$inst isPlaced]} {
        error "Unplaced input instance: [$inst getName]"
    }
    if {[$inst findITerm CLK] ne "NULL"} {incr registers}
}
if {$registers != 552} {
    error "Expected 552 registers; found $registers"
}

set before [connectivity_signature $block]

# Keep synchronizer protection during routing.
set sync {}
foreach {src first second budget} $chains {
    lappend sync $first $second
}
set sync [lsort -unique $sync]
if {[llength $sync] != 20} {
    error "Expected 20 distinct synchronizer cells"
}
foreach name $sync {set_dont_touch [get_cells $name]}

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met5
set_propagated_clock [get_clocks {wr_clk rd_clk}]


set buffer_name sky130_fd_sc_hd__buf_8
set master [[ord::get_db] findMaster $buffer_name]
if {$master eq "NULL"} {error "Buffer master missing: $buffer_name"}
if {[llength [get_lib_cells */$buffer_name]] == 0} {
    error "Buffer has no loaded Liberty model: $buffer_name"
}

set handle [open "$root/reports/synthesis/fifo_async_review/excluded.cells" r]
set excluded [split [string trim [read $handle]] "\n"]
close $handle
foreach pattern $excluded {
    if {$pattern ne "" && [string match $pattern $buffer_name]} {
        error "Selected buffer is excluded: $buffer_name"
    }
}

set targets {
    $abc$2805$auto$blifparse.cc:396:parse_blif$3001
    $abc$2805$auto$blifparse.cc:396:parse_blif$2900
    $abc$2805$auto$blifparse.cc:396:parse_blif$3250
    $abc$2805$auto$blifparse.cc:396:parse_blif$3290
    $abc$2805$auto$blifparse.cc:396:parse_blif$3180
}

# Recursively split along the larger spatial dimension.
# 32 records -> 16+16 -> four groups of eight.
proc spatial_groups {records depth} {
    if {$depth == 0} {return [list $records]}
    set xs [lsort -integer -index 0 $records]
    set ys [lsort -integer -index 1 $records]
    set dx [expr {[lindex [lindex $xs end] 0] - [lindex [lindex $xs 0] 0]}]
    set dy [expr {[lindex [lindex $ys end] 1] - [lindex [lindex $ys 0] 1]}]
    if {$dx >= $dy} {set ordered $xs} else {set ordered $ys}
    set half [expr {[llength $ordered]/2}]
    return [concat \
        [spatial_groups [lrange $ordered 0 [expr {$half-1}]] [expr {$depth-1}]] \
        [spatial_groups [lrange $ordered $half end] [expr {$depth-1}]]]
}

# Validate every target before changing connectivity.
set plans {}
set target_index 0
foreach name $targets {
    set inst [$block findInst $name]
    if {$inst eq "NULL"} {error "Missing target: $name"}
    set driver [$inst findITerm X]
    if {$driver eq "NULL"} {error "Missing output X: $name"}
    set net [$driver getNet]
    if {$net eq "NULL"} {error "Disconnected target: $name"}
    if {[llength [$net getBTerms]] != 0} {
        error "Unexpected top-level connection on [$net getName]"
    }

    set records {}
    foreach pin [$net getITerms] {
        if {$pin eq $driver} {continue}
        set term [$pin getMTerm]
        set sink [$pin getInst]
        if {[$term getIoType] ne "INPUT"
            || [$term getName] ne "S"
            || [[$sink getMaster] getName] ne "sky130_fd_sc_hd__mux2_1"} {
            error "Unexpected load on [$net getName]"
        }
        lassign [$sink getLocation] x y
        lappend records [list $x $y [$sink getName] [$term getName]]
    }
    if {[llength $records] != 32} {
        error "Expected 32 mux select loads on [$net getName]"
    }

    set groups [spatial_groups $records 2]
    set group_index 0
    foreach group $groups {
        set bn "ssbranch_buf_${target_index}_${group_index}"
        set nn "ssbranch_net_${target_index}_${group_index}"
        if {[$block findInst $bn] ne "NULL"
            || [$block findNet $nn] ne "NULL"} {
            error "Candidate name already exists: $bn / $nn"
        }
        if {[llength $group] != 8} {error "Expected eight loads per branch"}
        lappend plans [list [$net getName] $bn $nn $group]
        incr group_index
    }
    incr target_index
}

puts "===== INSERT CONTROL-NET BRANCH BUFFERS ====="
set added {}
set branch_map [dict create]
foreach plan $plans {
    lassign $plan original_net bn nn group
    set old_net [$block findNet $original_net]
    set new_net [odb::dbNet_create $block $nn]
    set buffer [odb::dbInst_create $block $master $bn]
    if {$new_net eq "NULL" || $buffer eq "NULL"} {
        error "Failed to create branch: $bn"
    }

    [$buffer findITerm A] connect $old_net
    [$buffer findITerm X] connect $new_net

    set sx 0
    set sy 0
    foreach record $group {
        lassign $record x y sink_name terminal
        set pin [[$block findInst $sink_name] findITerm $terminal]
        $pin disconnect
        $pin connect $new_net
        incr sx $x
        incr sy $y
    }
    $buffer setLocation [expr {int($sx/8)}] [expr {int($sy/8)}]
    $buffer setPlacementStatus PLACED

    lappend added $bn
    dict set branch_map $nn $original_net
    puts "$bn: $original_net -> $nn -> 8 mux select pins"
}

detailed_placement
check_placement -verbose

# Collapse only the 20 explicitly added buffers for comparison with
# the original full instance/pin/port signature.
proc normalized_signature {block branch_map added} {
    set result {}
    foreach entry [connectivity_signature $block] {
        if {[lindex $entry 0] eq "instance"} {
            if {[lsearch -exact $added [lindex $entry 1]] >= 0} {continue}
            set pins {}
            foreach pin [lindex $entry 3] {
                lassign $pin terminal net
                if {[dict exists $branch_map $net]} {
                    set net [dict get $branch_map $net]
                }
                lappend pins [list $terminal $net]
            }
            lset entry 3 [lsort $pins]
        }
        lappend result $entry
    }
    return [lsort $result]
}

puts "===== BRANCH CONNECTIVITY AUDIT ====="
if {[normalized_signature $block $branch_map $added] ne $before} {
    error "Original cell types or normalized connectivity changed"
}
foreach plan $plans {
    lassign $plan original_net bn nn group
    set buffer [$block findInst $bn]
    if {[[$buffer getMaster] getName] ne $buffer_name
        || [[[$buffer findITerm A] getNet] getName] ne $original_net
        || [[[$buffer findITerm X] getNet] getName] ne $nn} {
        error "Unexpected buffer connection: $bn"
    }
    if {[llength [[$block findNet $nn] getITerms]] != 9} {
        error "Expected one buffer output plus eight loads: $nn"
    }
}
if {[llength $added] != 20 || [llength [$block getInsts]] != 1516} {
    error "Unexpected final instance inventory"
}
foreach inst [$block getInsts] {
    if {![$inst isPlaced]} {error "Unplaced instance: [$inst getName]"}
}

puts "Original cell types and normalized connectivity preserved: 1496"
puts "Added branch buffers: 20"
puts "Final instance count: 1516"

puts "===== SS BRANCHED PLACEMENT ESTIMATE ====="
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

puts "===== BRANCHED PLACEMENT ELECTRICAL VIOLATIONS ====="
report_check_types -max_slew -max_capacitance -violators



write_db "$build/fifo_async_cts_ss_branched.odb"
write_def "$build/fifo_async_cts_ss_branched.def"
write_verilog "$build/fifo_async_cts_ss_branched.v"
puts "COMPLETED: SS branch-buffer candidate; equivalence and routing pending"
