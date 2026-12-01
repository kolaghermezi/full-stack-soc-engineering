source scripts/sta/rr_arbiter/sta.tcl

puts "\n===== MAX TRANSITION AUDIT ====="
report_check_types -max_transition -all_violators

puts "\n===== ELECTRICAL AUDIT COMPLETE ====="
