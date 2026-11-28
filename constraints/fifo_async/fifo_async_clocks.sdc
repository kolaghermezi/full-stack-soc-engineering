# ============================================================
# FIFO ASYNC — Preliminary timing constraints
# ============================================================
#
# These periods are illustrative engineering targets.
# They are NOT validated maximum operating frequencies.
#
# wr_clk: 100 MHz
# rd_clk: approximately 71.4 MHz
#
# Time units below assume nanosecond-based SDC units.
#
# Physical CDC timing constraints are NOT yet complete.
# ============================================================

create_clock -name wr_clk \
    -period 10.000 \
    [get_ports wr_clk]

create_clock -name rd_clk \
    -period 14.000 \
    [get_ports rd_clk]

# ============================================================
# TODO: Define IO timing relative to each interface clock.
# TODO: Constrain Gray-pointer CDC routing.
# TODO: Preserve synchronizer stages in mapped netlist.
# TODO: Check synchronizer stage1 -> stage2 timing.
# TODO: Check reset and interface timing.
# ============================================================

# Do not add blanket false paths yet.
