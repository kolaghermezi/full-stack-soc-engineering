#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../../.."

WIDTH="${1:-32}"
VARIANT="${2:-sky130}"

: "${SKY130_HD_VERILOG:?SKY130_HD_VERILOG is not set}"

NETLIST="build/register_slice/c0/${VARIANT}/register_slice_w${WIDTH}.v"
LOG="reports/formal/register_slice/c0/equiv_${VARIANT}_w${WIDTH}.log"

test -f "$NETLIST"

echo "===== EQUIVALENCE WIDTH=$WIDTH VARIANT=$VARIANT ====="

yosys -Q -T -l "$LOG" -p "
    # Gate implementation and functional cell models
    read_verilog -sv formal/register_slice/models/sky130_udp_compat.v

    read_verilog -sv \
        -DFUNCTIONAL \
        -DNO_PRIMITIVES \
        -DUNIT_DELAY= \
        $SKY130_HD_VERILOG/sky130_fd_sc_hd.v

    read_verilog $NETLIST

    hierarchy -check -top register_slice
    proc
    flatten
    opt_clean

    rename register_slice gate

    # Reference RTL
    read_verilog -sv rtl/common/register_slice.sv
    chparam -set DATA_WIDTH $WIDTH register_slice

    proc register_slice
    opt register_slice

    rename register_slice gold

    # Establish equivalence relationships
    equiv_make gold gate equiv

    equiv_simple
    equiv_induct -seq 10

    equiv_status -assert
" > /dev/null 2>&1 || {
    echo "FAIL: Equivalence proof did not complete"
    grep -nE 'ERROR:|Unproven|unproven|FAIL|failed' "$LOG" \
        | tail -25 || true
    tail -35 "$LOG"
    exit 1
}

echo "PASS: RTL-to-SKY130 equivalence"
