#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

LIB="$HOME/.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

CONSTR="constraints/skid_buffer/abc_timing.constr"

mkdir -p build/skid_buffer/sky130_timing_filtered_v2
mkdir -p reports/synthesis/skid_buffer/sky130_timing_filtered_v2

for clear in 0 1; do
    name="skid_w128_c${clear}"

    netlist="build/skid_buffer/sky130_timing_filtered_v2/${name}.v"
    json="build/skid_buffer/sky130_timing_filtered_v2/${name}.json"
    log="reports/synthesis/skid_buffer/sky130_timing_filtered_v2/${name}.log"

    echo "===== TIMING-DRIVEN MAP ${name} ====="

    if ! yosys -Q -T -l "$log" -p "
        read_verilog -sv rtl/common/skid_buffer.sv

        chparam -set DATA_WIDTH 128 \
                -set CLEAR_DATA_ON_RESET ${clear} \
                skid_buffer

        hierarchy -check -top skid_buffer

        synth -top skid_buffer -noabc

        dfflibmap -liberty ${LIB}

        abc -liberty ${LIB} \
            -dont_use sky130_fd_sc_hd__lpflow_* \
            -dont_use sky130_fd_sc_hd__clkbuf_* \
            -dont_use sky130_fd_sc_hd__clkinv_* \
            -dont_use sky130_fd_sc_hd__and3_1 \
            -constr ${CONSTR} \
            -D 10000

        clean

        read_liberty -lib -ignore_miss_func ${LIB}

        check -assert

        stat -liberty ${LIB}

        write_verilog -noattr -noexpr ${netlist}
        write_json ${json}
    " >/dev/null 2>&1; then
        echo "MAPPING ERROR"
        tail -50 "$log"
        exit 1
    fi

    if ! grep -q "Found and reported 0 problems" "$log"; then
        echo "STRUCTURAL CHECK ERROR"
        tail -50 "$log"
        exit 1
    fi

    grep "Chip area for module" "$log" | tail -1
    echo "PASS: ${name}"
done
