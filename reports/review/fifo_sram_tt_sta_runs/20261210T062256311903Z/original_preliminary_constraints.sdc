# Preliminary pre-layout timing constraints
# These are characterization assumptions, not signoff budgets.

create_clock -name wr_clk -period 10.000 [get_ports wr_clk]
create_clock -name rd_clk -period 14.000 [get_ports rd_clk]

# Write interface
set_input_delay 2.0 -clock wr_clk \
    [get_ports {in_valid in_data*}]

set_output_delay 2.0 -clock wr_clk \
    [get_ports {in_ready full}]

# Read interface
set_input_delay 2.0 -clock rd_clk \
    [get_ports out_ready]

set_output_delay 2.0 -clock rd_clk \
    [get_ports {out_valid out_data* empty}]

# Synchronous resets need explicit timing/sequence review.
# Do not invent external reset arrival budgets here.

# CDC crossings require targeted constraints.
# Do not apply blanket set_clock_groups exceptions here.

# Preliminary synchronous-reset timing assumptions.
# These do not establish safe reset release or RDC signoff.
set_input_delay 2.0 -clock wr_clk [get_ports wr_rst_n]
set_input_delay 2.0 -clock rd_clk [get_ports rd_rst_n]
