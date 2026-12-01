source scripts/sta/rr_arbiter/sta.tcl

puts "\n===== DETAILED MAX-DELAY PATH ====="

report_checks \
    -path_delay max \
    -group_count 5 \
    -fields {capacitance slew input_pin net} \
    -digits 4

puts "\n===== DETAILED MIN-DELAY PATH ====="

report_checks \
    -path_delay min \
    -group_count 5 \
    -fields {capacitance slew input_pin net} \
    -digits 4

puts "\n===== PATH DETAIL COMPLETE ====="
