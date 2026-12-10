#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

: "${SKY130_LIB:?Set SKY130_LIB to the SKY130 HD TT Liberty path}"

if [[ ! -f "$SKY130_LIB" ]]; then
    echo "ERROR: Liberty file not found: $SKY130_LIB" >&2
    exit 1
fi

OUT="build/register_slice/c0/sky130"
RPT="reports/synthesis/register_slice/c0/sky130"

mkdir -p "$OUT" "$RPT"

for w in 1 8 16 32 64 128; do
    echo "===== SKY130 REGISTER SLICE W=$w ====="

    log="$RPT/w${w}.log"
    netlist="$OUT/register_slice_w${w}.v"
    json="$OUT/register_slice_w${w}.json"

    # Remove previous outputs so stale results cannot pass validation.
    rm -f "$netlist" "$json"

    yosys -Q -T -l "$log" -p "
        read_verilog -sv rtl/common/register_slice.sv
        chparam -set DATA_WIDTH $w register_slice
        hierarchy -check -top register_slice

        synth -top register_slice -noabc

        dfflibmap -liberty $SKY130_LIB
        abc -liberty $SKY130_LIB -dont_use sky130_fd_sc_hd__lpflow_*

        read_liberty -lib $SKY130_LIB

        clean
        check -assert

        stat -liberty $SKY130_LIB

        write_verilog -noattr $netlist
        write_json $json
    " > /dev/null 2>&1 || {
        echo "FAIL: WIDTH=$w"
        tail -35 "$log"
        exit 1
    }

    test -s "$netlist"
    test -s "$json"

    echo "PASS: WIDTH=$w"
done

echo "PASS: 6/6 SKY130 mapping runs completed"
