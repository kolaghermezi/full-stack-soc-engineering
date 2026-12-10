source scripts/sta/rr_arbiter/sta.tcl

puts "\n===== NET PROPERTY PROBE ====="

set net [get_nets _117_]

puts "Net: [get_full_name $net]"

foreach property {
    name
    full_name
    capacitance
    total_capacitance
    fanout
} {
    if {[catch {
        set value [get_property -object_type net $net $property]
    } result]} {
        puts "$property: unsupported ($result)"
    } else {
        puts "$property: $value"
    }
}

puts "\n===== DRIVER PIN PROPERTY PROBE ====="

set pin [get_pins _346_/Y]

foreach property {
    name
    full_name
    direction
    capacitance
    max_capacitance
    max_transition
    lib_pin
} {
    if {[catch {
        set value [get_property -object_type pin $pin $property]
    } result]} {
        puts "$property: unsupported ($result)"
    } else {
        puts "$property: $value"
    }
}

puts "\n===== PROPERTY PROBE COMPLETE ====="
