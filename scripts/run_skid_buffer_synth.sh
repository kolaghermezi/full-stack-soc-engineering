#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p reports/synthesis/skid_buffer
mkdir -p build/skid_buffer

passed=0
total=0

for width in 1 8 32 64 128; do
    for clear in 0 1; do

        name="skid_w${width}_c${clear}"
        log="reports/synthesis/skid_buffer/${name}.log"
        netlist="build/skid_buffer/${name}.v"
        json="build/skid_buffer/${name}.json"

        echo "===== SYNTHESIZING ${name} ====="

        total=$((total + 1))

        yosys -Q -T -l "$log" -p "
            read_verilog -sv rtl/common/skid_buffer.sv

            chparam -set DATA_WIDTH ${width} \
                    -set CLEAR_DATA_ON_RESET ${clear} \
                    skid_buffer

            hierarchy -check -top skid_buffer

            synth -top skid_buffer

            check -assert

            stat -width

            write_verilog -noattr ${netlist}
            write_json ${json}
        " >/dev/null

        if grep -q "Found and reported 0 problems" "$log"; then
            echo "PASS ${name}"
            passed=$((passed + 1))
        else
            echo "CHECK REQUIRED ${name}"
            tail -35 "$log"
            exit 1
        fi

        echo "--- Cell statistics ---"
        grep -A 24 '^=== skid_buffer ===' "$log" | tail -25
        echo
    done
done

echo "GENERIC SYNTHESIS: ${passed}/${total} PASS"
