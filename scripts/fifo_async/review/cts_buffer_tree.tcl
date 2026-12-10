
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
read_db "$root/build/fifo_async/review/placement_repaired/fifo_async_repaired.odb"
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



set build "$root/build/fifo_async/review/cts"
set reports "$root/reports/timing/fifo_async_review/cts"
file mkdir $build $reports
set block [ord::get_db_block]

proc data_signature {inst} {
    set master [$inst getMaster]
    set pins {}
    foreach pin [$inst getITerms] {
        set terminal [$pin getMTerm]
        if {[$terminal getName] eq "CLK"} {continue}
        set net [$pin getNet]
        set name "<unconnected>"
        if {$net ne "NULL"} {set name [$net getName]}
        lappend pins [list [$terminal getName] $name]
    }
    return [list [$master getName] [lsort $pins]]
}

set original [dict create]
set domains [dict create]
foreach inst [$block getInsts] {
    set name [$inst getName]
    dict set original $name [data_signature $inst]
    set pin [$inst findITerm CLK]
    if {$pin ne "NULL"} {
        set net [$pin getNet]
        set clock [$net getName]
        if {$clock ni {wr_clk rd_clk}} {
            error "Unexpected pre-CTS clock: $name -> $clock"
        }
        dict set domains $name $clock
    }
}
if {[dict size $original] != 1403 || [dict size $domains] != 552} {
    error "Unexpected input instance/register inventory"
}

set sync {}
foreach {src first second budget} $chains {
    lappend sync $first $second
}
set sync [lsort -unique $sync]
if {[llength $sync] != 20} {error "Expected 20 synchronizer cells"}
# Allow CTS to reconnect synchronizer clock pins.
# Original cell types and non-clock connections remain audited below.
foreach name $sync {unset_dont_touch [get_cells $name]}

set handle [open "$root/reports/synthesis/fifo_async_review/excluded.cells" r]
set excluded [split [string trim [read $handle]] "\n"]
close $handle
set_dont_use $excluded

# These cells are allowed specifically for clock-tree construction.
set clock_buffers {
    sky130_fd_sc_hd__clkbuf_2
    sky130_fd_sc_hd__clkbuf_4
    sky130_fd_sc_hd__clkbuf_8
    sky130_fd_sc_hd__clkbuf_16
}
unset_dont_use $clock_buffers

set_wire_rc -signal -layer met2
set_wire_rc -clock -layer met5

puts "===== CLOCK TREE SYNTHESIS ====="
clock_tree_synthesis \
    -clk_nets {wr_clk rd_clk} \
    -root_buf sky130_fd_sc_hd__clkbuf_16 \
    -buf_list $clock_buffers

# Restore synchronizer protection after clock-tree insertion.
foreach name $sync {set_dont_touch [get_cells $name]}

detailed_placement
check_placement -verbose

puts "===== ORIGINAL DATA-PATH AUDIT ====="
dict for {name expected} $original {
    set inst [$block findInst $name]
    if {$inst eq "NULL"} {error "Original instance removed: $name"}
    if {[data_signature $inst] ne $expected} {
        error "Original cell type or non-clock connection changed: $name"
    }
}

proc clock_root {net allowed} {
    set visited {}
    while {1} {
        if {$net eq "NULL"} {error "Unconnected clock"}
        set name [$net getName]
        if {[lsearch -exact $visited $name] >= 0} {error "Clock cycle"}
        lappend visited $name
        foreach port [$net getBTerms] {
            set root [$port getName]
            if {$root in {wr_clk rd_clk}} {return $root}
        }
        set drivers {}
        foreach pin [$net getITerms] {
            set terminal [$pin getMTerm]
            if {[$terminal getIoType] eq "OUTPUT"} {lappend drivers $pin}
        }
        if {[llength $drivers] != 1} {error "Ambiguous clock driver: $name"}
        set inst [[lindex $drivers 0] getInst]
        set master [$inst getMaster]
        if {[lsearch -exact $allowed [$master getName]] < 0} {
            error "Unexpected clock-tree cell: [$master getName]"
        }
        set input [$inst findITerm A]
        if {$input eq "NULL"} {error "Clock-buffer input missing"}
        set net [$input getNet]
    }
}

set counts [dict create wr_clk 0 rd_clk 0]
dict for {name expected} $domains {
    set inst [$block findInst $name]
    set pin [$inst findITerm CLK]
    set actual [clock_root [$pin getNet] $clock_buffers]
    if {$actual ne $expected} {error "Clock domain changed: $name"}
    dict incr counts $actual
}
foreach inst [$block getInsts] {
    if {![$inst isPlaced]} {error "Unplaced instance: [$inst getName]"}
}
puts "Original cells/data connections preserved: 1403"
puts "Register clock domains preserved: 552"
puts "Clock-domain register counts: $counts"
puts "Final instance count: [llength [$block getInsts]]"

set_propagated_clock [get_clocks {wr_clk rd_clk}]
puts "===== POST-CTS PLACEMENT ESTIMATE ====="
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

puts "===== POST-CTS ELECTRICAL VIOLATIONS ====="
report_check_types -max_slew -max_capacitance -violators

write_db "$build/fifo_async_cts.odb"
write_def "$build/fifo_async_cts.def"
write_verilog "$build/fifo_async_cts.v"

puts "COMPLETED: FIFO CTS audit"
