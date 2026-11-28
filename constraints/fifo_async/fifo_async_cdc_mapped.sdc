# Sky130-mapped CDC timing constraints.
# Valid for the current fifo_async_sky130.v netlist only.
#
# Source Gray Q -> destination synchronizer stage1 D.
# Max-delay objectives are preliminary, not physical signoff.
#
# No blanket asynchronous clock groups.
# Do not false-path sync1 -> sync2.

# WRITE -> READ
# Source clock: wr_clk, period 10 ns
foreach {src dst} {
    _0904_ _0909_
    _0905_ _0910_
    _0906_ _0911_
    _0907_ _0912_
    _0908_ _0913_
} {
    set_max_delay 10.0 -ignore_clock_latency \
        -from [get_cells $src] \
        -to   [get_cells $dst]

    set_false_path -hold \
        -from [get_cells $src] \
        -to   [get_cells $dst]
}

# READ -> WRITE
# Source clock: rd_clk, period 14 ns
foreach {src dst} {
    _0894_ _0919_
    _0895_ _0920_
    _0896_ _0921_
    _0897_ _0922_
    _0898_ _0923_
} {
    set_max_delay 14.0 -ignore_clock_latency \
        -from [get_cells $src] \
        -to   [get_cells $dst]

    set_false_path -hold \
        -from [get_cells $src] \
        -to   [get_cells $dst]
}
