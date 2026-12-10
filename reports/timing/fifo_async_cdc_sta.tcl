read_liberty $::env(SKY130_LIB)
read_verilog build/fifo_async/fifo_async_sky130.v
link_design fifo_async

read_sdc constraints/fifo_async/fifo_async_pre_sta.sdc
read_sdc constraints/fifo_async/fifo_async_cdc_mapped.sdc

puts "\n=== CONSTRAINT COVERAGE ==="
check_setup

puts "\n=== WRITE TO READ: ALL 5 GRAY BITS ==="
foreach {src dst} {
    _0904_ _0909_
    _0905_ _0910_
    _0906_ _0911_
    _0907_ _0912_
    _0908_ _0913_
} {
    puts "\nCDC path: $src -> $dst"
    report_checks -from [get_cells $src] \
                  -to [get_cells $dst] \
                  -path_delay max
}

puts "\n=== READ TO WRITE: ALL 5 GRAY BITS ==="
foreach {src dst} {
    _0894_ _0919_
    _0895_ _0920_
    _0896_ _0921_
    _0897_ _0922_
    _0898_ _0923_
} {
    puts "\nCDC path: $src -> $dst"
    report_checks -from [get_cells $src] \
                  -to [get_cells $dst] \
                  -path_delay max
}

puts "\n=== READ-DOMAIN SYNC1 TO SYNC2: SETUP ==="
report_checks -from [get_cells _0909_] \
              -to [get_cells _0914_] \
              -path_delay max

puts "\n=== READ-DOMAIN SYNC1 TO SYNC2: HOLD ==="
report_checks -from [get_cells _0909_] \
              -to [get_cells _0914_] \
              -path_delay min

puts "\n=== WRITE-DOMAIN SYNC1 TO SYNC2: SETUP ==="
report_checks -from [get_cells _0919_] \
              -to [get_cells _0852_] \
              -path_delay max

puts "\n=== WRITE-DOMAIN SYNC1 TO SYNC2: HOLD ==="
report_checks -from [get_cells _0919_] \
              -to [get_cells _0852_] \
              -path_delay min
