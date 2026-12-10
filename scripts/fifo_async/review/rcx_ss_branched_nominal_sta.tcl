
set ::file_continue_on_error 0
set root $::env(FIFO_REVIEW_ROOT)
read_db "$root/build/fifo_async/review/detailed_route_ss_branched/fifo_async_detailed_route_ss_branched.odb"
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




set build "$root/build/fifo_async/review/rcx_ss_branched_nominal"
set reports "$root/reports/timing/fifo_async_review/rcx_ss_branched_nominal"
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
    error "Expected 1516 instances in the detailed-route checkpoint"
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


set rules "$::env(FIFO_PDK)/libs.tech/openlane/rules.openrcx.sky130A.nom.calibre"
set spef "$build/fifo_async_ss_branched_nominal.spef"

puts "===== EXTRACTION INPUTS ====="
puts "Cell Liberty: $::env(SKY130_LIB)"
puts "RC rules: $rules"
puts "Output SPEF: $spef"

if {![file readable $rules]} {
    error "Extraction rules are not readable: $rules"
}

puts "===== NOMINAL ROUTED PARASITIC EXTRACTION ====="
define_process_corner -ext_model_index 0 nominal
extract_parasitics -ext_model_file $rules -corner_cnt 1
write_spef $spef

if {![file exists $spef] || [file size $spef] == 0} {
    error "SPEF export failed or produced an empty file"
}

set handle [open $spef r]
set extracted_nets 0
while {[gets $handle line] >= 0} {
    if {[regexp {^\*D_NET[[:space:]]} $line]} {
        incr extracted_nets
    }
}
close $handle
if {$extracted_nets == 0} {
    error "SPEF contains no D_NET sections"
}
puts "SPEF net sections: $extracted_nets"
puts "SPEF size: [file size $spef] bytes"

puts "===== EXTRACTION CONNECTIVITY AUDIT ====="
if {[connectivity_signature $block] ne $before} {
    error "Instances, cell types, pin connections, or ports changed"
}
puts "Instances and all pin connections preserved: 1516"
puts "Register clock connections preserved: 552"

puts "===== LOAD EXTRACTED SPEF INTO STA ====="
read_spef $spef
set_propagated_clock [get_clocks {wr_clk rd_clk}]

puts "===== PARASITIC ANNOTATION COVERAGE ====="
if {[llength [info commands report_parasitic_annotation]]} {
    report_parasitic_annotation
} else {
    puts "Annotation-report command unavailable; review SPEF import diagnostics."
}

puts "===== EXTRACTED NOMINAL-RC TIMING ====="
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

puts "===== EXTRACTED NOMINAL-RC ELECTRICAL VIOLATIONS ====="
report_check_types -max_slew -max_capacitance -violators



puts "COMPLETED: FIFO nominal-RC extraction and STA reporting"
