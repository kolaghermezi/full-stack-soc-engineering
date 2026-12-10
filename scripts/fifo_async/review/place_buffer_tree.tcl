set ::file_continue_on_error 0

set root $::env(FIFO_REVIEW_ROOT)

set pdk $::env(FIFO_PDK)
read_lef "$pdk/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef"
read_lef "$pdk/libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef"

read_liberty $::env(SKY130_LIB)
read_verilog "$root/build/fifo_async/review/buffer_tree/fifo_async.v"
link_design fifo_async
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


set build "$root/build/fifo_async/review/placement"
set reports "$root/reports/timing/fifo_async_review/placement"
file mkdir $build $reports

proc signature {block} {
    set result {}
    foreach inst [$block getInsts] {
        set master [$inst getMaster]
        set connections {}
        foreach pin [$inst getITerms] {
            set term [$pin getMTerm]
            set net [$pin getNet]
            set name "<unconnected>"
            if {$net ne "NULL"} {
                set name [$net getName]
            }
            lappend connections [list [$term getName] $name]
        }
        lappend result [list [$inst getName] [$master getName] \
            [lsort $connections]]
    }
    return [lsort $result]
}

set block [ord::get_db_block]
set before [signature $block]
if {[llength $before] != 1403} {
    error "Expected 1403 buffered implementation cells"
}

set sync {}
foreach {src first second budget} $chains {
    lappend sync $first $second
}
set sync [lsort -unique $sync]
if {[llength $sync] != 20} {
    error "Expected 20 distinct synchronizer cells"
}
foreach name $sync {
    set cell [get_cells $name]
    if {[llength $cell] != 1} {
        error "Missing synchronizer cell: $name"
    }
    set_dont_touch $cell
}
puts "Synchronizer cells protected from resizer changes: 20"

puts "===== FLOORPLAN AND PLACEMENT ====="
# Experimental floorplan dimensions in microns.
initialize_floorplan \
    -die_area {0 0 300 300} \
    -core_area {10 10 290 290} \
    -site unithd
make_tracks
place_pins -hor_layers met3 -ver_layers met2 -random
global_placement -density 0.45
detailed_placement
check_placement -verbose

puts "===== IMPLEMENTATION AUDIT ====="
set block [ord::get_db_block]
if {[signature $block] ne $before} {
    error "Cell types, instances, or connectivity changed"
}
foreach inst [$block getInsts] {
    if {![$inst isPlaced]} {
        error "Unplaced instance: [$inst getName]"
    }
}
puts "Instances, cell types and connectivity preserved: 1403"

# Diagnostic origin-to-origin distances, not an MTBF acceptance test.
set dbu [$block getDbUnitsPerMicron]
set handle [open "$reports/synchronizer_distances.rpt" w]
foreach {src first second budget} $chains {
    set a [$block findInst $first]
    set b [$block findInst $second]
    lassign [$a getLocation] ax ay
    lassign [$b getLocation] bx by
    set distance [expr {(abs($ax-$bx)+abs($ay-$by))/double($dbu)}]
    puts $handle "$first -> $second : $distance um Manhattan origin distance"
}
close $handle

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

write_db "$build/fifo_async_placed.odb"
write_def "$build/fifo_async_placed.def"
write_verilog "$build/fifo_async_placed.v"

puts "COMPLETED: FIFO placement audit"
