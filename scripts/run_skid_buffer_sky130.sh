#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

LIB="$HOME/.ciel/ciel/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

if [[ ! -f "$LIB" ]]; then
    echo "ERROR: SKY130 HD Liberty not found: $LIB"
    exit 1
fi

mkdir -p reports/synthesis/skid_buffer/sky130
mkdir -p build/skid_buffer/sky130

passed=0
total=0

for width in 1 8 32 64 128; do
    for clear in 0 1; do

        name="skid_w${width}_c${clear}"

        log="reports/synthesis/skid_buffer/sky130/${name}.log"
        netlist="build/skid_buffer/sky130/${name}.v"
        json="build/skid_buffer/sky130/${name}.json"

        echo "===== SKY130 MAPPING ${name} ====="

        total=$((total + 1))

        if yosys -Q -T -l "$log" -p "
            read_verilog -sv rtl/common/skid_buffer.sv

            chparam -set DATA_WIDTH ${width} \
                    -set CLEAR_DATA_ON_RESET ${clear} \
                    skid_buffer

            hierarchy -check -top skid_buffer

            synth -top skid_buffer -noabc

            dfflibmap -liberty ${LIB}

            abc -liberty ${LIB} -dont_use sky130_fd_sc_hd__lpflow_isobufsrc_1

            clean

            read_liberty -lib -ignore_miss_func ${LIB}

            check -assert

            stat -liberty ${LIB}

            write_verilog -noattr -noexpr ${netlist}
            write_json ${json}
        " >/dev/null 2>&1; then

            if grep -q "Found and reported 0 problems" "$log"; then
                echo "PASS ${name}"
                passed=$((passed + 1))
            else
                echo "STRUCTURAL CHECK REQUIRED ${name}"
                tail -50 "$log"
                exit 1
            fi
        else
            echo "MAPPING FAILED ${name}"
            tail -80 "$log"
            exit 1
        fi

        echo "--- Final statistics ---"
        sed -n '/^=== skid_buffer ===/,/End of script/p' \
            "$log" | tail -45

        echo
    done
done

echo "SKY130 MAPPING: ${passed}/${total} PASS"
