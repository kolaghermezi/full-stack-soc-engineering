
set root $::env(FIFO_REVIEW_ROOT)
read_liberty $::env(SKY130_LIB)
read_verilog "$root/build/fifo_async/fifo_async_sky130.v"
link_design fifo_async

read_sdc "$root/constraints/fifo_async/fifo_async_pre_sta.sdc"
read_sdc "$root/constraints/fifo_async/fifo_async_cdc_mapped.sdc"

puts "===== UNITS ====="
report_units
puts "===== CONSTRAINT COVERAGE ====="
check_setup -verbose

proc report_pair {label src dst delay} {
    foreach cell [list $src $dst] {
        if {[llength [get_cells $cell]] != 1} {
            error "Expected exactly one cell: $cell"
        }
    }
    puts "===== PATH $label $src $dst $delay ====="
    report_checks -from [get_cells $src] -to [get_cells $dst] \
        -path_delay $delay
}

# Five source -> stage1 paths in each direction.
foreach {src dst} {
    _0904_ _0909_
    _0905_ _0910_
    _0906_ _0911_
    _0907_ _0912_
    _0908_ _0913_
    _0894_ _0919_
    _0895_ _0920_
    _0896_ _0921_
    _0897_ _0922_
    _0898_ _0923_
} {
    report_pair crossing $src $dst max
}

# All five stage1 -> stage2 paths in each destination domain.
foreach {src dst} {
    _0909_ _0914_
    _0910_ _0915_
    _0911_ _0916_
    _0912_ _0917_
    _0913_ _0918_
    _0919_ _0852_
    _0920_ _0853_
    _0921_ _0854_
    _0922_ _0855_
    _0923_ _0856_
} {
    report_pair interstage $src $dst max
    report_pair interstage $src $dst min
}

puts "===== ELECTRICAL CHECKS ====="
report_check_types -max_slew -max_capacitance -violators
puts "COMPLETED: FIFO all-bit pre-layout timing audit"
