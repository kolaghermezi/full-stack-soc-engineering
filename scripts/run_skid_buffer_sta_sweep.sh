#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

export SKY130_LIB="$HOME/.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

mkdir -p reports/timing/skid_buffer

for width in 1 8 32 64 128; do
    for clear in 0 1; do

        name="skid_w${width}_c${clear}"

        export SKID_NETLIST="build/skid_buffer/sky130/${name}.v"

        log="reports/timing/skid_buffer/${name}_sta.log"

        echo "===== STA ${name} ====="

        sta -exit scripts/run_skid_buffer_sta.tcl \
            > "$log" 2>&1

        if grep -q '^Error:' "$log"; then
            echo "STA COMMAND ERROR: ${name}"
            grep '^Error:' "$log"
            exit 1
        fi

        echo "--- Reported timing slacks ---"

        grep 'slack (' "$log" | head -2

        echo
    done
done

echo "STA SWEEP EXECUTION COMPLETE"
