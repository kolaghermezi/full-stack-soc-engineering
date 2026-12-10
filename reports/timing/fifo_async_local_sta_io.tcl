read_liberty $::env(SKY130_LIB)

read_verilog build/fifo_async/fifo_async_sky130.v
link_design fifo_async

read_sdc constraints/fifo_async/fifo_async_pre_sta.sdc

puts "\n=== WRITE-DOMAIN SETUP ==="
report_checks -from [get_clocks wr_clk] \
              -to [get_clocks wr_clk] \
              -path_delay max

puts "\n=== WRITE-DOMAIN HOLD ==="
report_checks -from [get_clocks wr_clk] \
              -to [get_clocks wr_clk] \
              -path_delay min

puts "\n=== READ-DOMAIN SETUP ==="
report_checks -from [get_clocks rd_clk] \
              -to [get_clocks rd_clk] \
              -path_delay max

puts "\n=== READ-DOMAIN HOLD ==="
report_checks -from [get_clocks rd_clk] \
              -to [get_clocks rd_clk] \
              -path_delay min

puts "\n=== WRITE INPUT TO REGISTER ==="
report_checks -from [get_ports {in_valid in_data*}] \
              -to [get_clocks wr_clk] -path_delay max

puts "\n=== READ INPUT TO REGISTER ==="
report_checks -from [get_ports out_ready] \
              -to [get_clocks rd_clk] -path_delay max

puts "\n=== WRITE REGISTER TO OUTPUT ==="
report_checks -from [get_clocks wr_clk] \
              -to [get_ports {in_ready full}] -path_delay max

puts "\n=== READ REGISTER TO OUTPUT ==="
report_checks -from [get_clocks rd_clk] \
              -to [get_ports {out_valid out_data* empty}] \
              -path_delay max

puts "\n=== REMAINING CONSTRAINT GAPS ==="
check_setup
