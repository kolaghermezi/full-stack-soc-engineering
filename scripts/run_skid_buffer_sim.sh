#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p reports/simulation/skid_buffer

passed=0
total=0

for width in 1 8 32 64 128; do
    for clear in 0 1; do
        for seed in 1 42 12345; do
            name="w${width}_c${clear}_s${seed}"
            output="reports/simulation/skid_buffer"

            echo "===== $name ====="

            iverilog -g2012 \
                -s tb_skid_buffer_v2 \
                -Ptb_skid_buffer_v2.DATA_WIDTH="$width" \
                -Ptb_skid_buffer_v2.CLEAR_DATA_ON_RESET="$clear" \
                -Ptb_skid_buffer_v2.SEED="$seed" \
                -o "$output/${name}.vvp" \
                rtl/common/skid_buffer.sv \
                tb/random/skid_buffer/tb_skid_buffer_v2.sv

            total=$((total + 1))

            vvp "$output/${name}.vvp" \
                | tee "$output/${name}.log"

            grep -q "^PASS WIDTH=" "$output/${name}.log"

            passed=$((passed + 1))
        done
    done
done

echo "SKID BUFFER SIMULATION: ${passed}/${total} PASS"
