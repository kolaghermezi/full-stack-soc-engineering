source scripts/sta/rr_arbiter/sta.tcl

puts "\n===== NET INVENTORY BEGIN ====="

if {[catch {set nets [get_nets *]} err]} {
    puts stderr "FATAL: get_nets failed: $err"
    exit 1
}

set count [llength $nets]
puts "NET_COUNT $count"

if {$count == 0} {
    puts stderr "FATAL: No nets found"
    exit 1
}

set completed 0

foreach net $nets {

    if {[catch {
        set name [get_full_name $net]
        puts "===== NET_BEGIN $name ====="
        report_net -connections -verbose -digits 6 $name
        puts "===== NET_END $name ====="
    } err]} {
        puts stderr "FATAL: Net inventory failed: $err"
        exit 1
    }

    incr completed
}

puts "NETS_COMPLETED $completed"
puts "===== NET INVENTORY COMPLETE ====="
