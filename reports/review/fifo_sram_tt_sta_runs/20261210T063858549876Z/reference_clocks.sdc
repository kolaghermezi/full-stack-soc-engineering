# Isolated internal diagnostic. External budgets intentionally unassigned.
create_clock -name wr_clk -period 10.0 -waveform {0 5.0} [get_ports wr_clk]
create_clock -name rd_clk -period 14.0 -waveform {0 7.0} [get_ports rd_clk]
