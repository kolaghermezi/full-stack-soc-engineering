source scripts/sta/rr_arbiter/sta.tcl

puts "\n===== TOP 12 MAXIMUM-DELAY PATHS ====="
report_checks -path_delay max -group_count 12

puts "\n===== TOP 12 MINIMUM-DELAY PATHS ====="
report_checks -path_delay min -group_count 12

puts "\n===== MAXIMUM TRANSITION VIOLATIONS ====="
report_check_types -max_transition -all_violators

puts "\n===== DIAGNOSTICS COMPLETE ====="
