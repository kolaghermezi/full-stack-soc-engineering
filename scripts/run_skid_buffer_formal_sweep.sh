#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p formal/skid_buffer/sweep_configs
mkdir -p reports/formal/skid_buffer/sweep

passed=0
total=0

for width in 1 8 32 64 128; do
    for clear in 0 1; do

        name="skid_pdr_w${width}_c${clear}"
        config="formal/skid_buffer/sweep_configs/${name}.sby"
        log="reports/formal/skid_buffer/sweep/${name}.log"

        cat > "$config" <<SBY
[options]
mode prove
depth 40

[engines]
abc pdr

[script]
read -formal -sv skid_buffer.sv skid_buffer_formal.sv
chparam -set DATA_WIDTH ${width} -set CLEAR_DATA_ON_RESET ${clear} skid_buffer_formal
prep -top skid_buffer_formal

[files]
rtl/common/skid_buffer.sv
formal/skid_buffer/skid_buffer_formal.sv
SBY

        echo "===== ${name} ====="
        total=$((total + 1))

        if sby -f "$config" > "$log" 2>&1; then
            if grep -q 'DONE (PASS' "$log"; then
                echo "PASS ${name}"
                passed=$((passed + 1))
            else
                echo "INCONCLUSIVE ${name}"
                tail -30 "$log"
                exit 1
            fi
        else
            echo "FAIL ${name}"
            tail -50 "$log"
            exit 1
        fi
    done
done

echo
echo "FORMAL SWEEP: ${passed}/${total} PASS"
