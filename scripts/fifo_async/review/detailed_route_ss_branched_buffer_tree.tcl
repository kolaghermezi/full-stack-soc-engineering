
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
read_db "$root/build/fifo_async/review/global_route_ss_branched/fifo_async_global_route_ss_branched.odb"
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




set build "$root/build/fifo_async/review/detailed_route_ss_branched"
set reports "$root/reports/timing/fifo_async_review/detailed_route_ss_branched"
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
if {[llength [$block getInsts]] != 1516} {
    error "Expected 1516 instances in the global-route checkpoint"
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


puts "===== READ GLOBAL-ROUTE GUIDES ====="
read_guides "$root/build/fifo_async/review/global_route_ss_branched/fifo_async_global_route_ss_branched.guide"

puts "===== DETAILED ROUTING ====="
set_routing_layers -signal met1-met5 -clock met1-met5

detailed_route \
    -bottom_routing_layer met1 \
    -top_routing_layer met5 \
    -output_drc "$reports/fifo_async_drc.rpt" \
    -output_maze "$reports/fifo_async_maze.log" \
    -verbose 1

puts "===== DETAILED-ROUTE CONNECTIVITY AUDIT ====="
if {[connectivity_signature $block] ne $before} {
    error "Instances, cell types, pin connections, or ports changed"
}
check_placement -verbose
puts "Instances and all pin connections preserved: 1516"
puts "Register clock connections preserved: 552"

# Save the routed candidate for inspection and subsequent extraction.
write_db "$build/fifo_async_detailed_route_ss_branched.odb"
write_def "$build/fifo_async_detailed_route_ss_branched.def"
write_verilog "$build/fifo_async_detailed_route_ss_branched.v"

puts "DRC report: $reports/fifo_async_drc.rpt"
puts "Timing requires a separate post-route parasitic extraction step."
puts "COMPLETED: FIFO detailed-route execution and connectivity audit"
