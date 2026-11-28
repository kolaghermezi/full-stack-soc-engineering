#!/usr/bin/env bash
# Section 12: technology-independent synthesis sweep for the production FIFO.
set -euo pipefail
cd "${1:-$HOME/ca_soc_engineering/full-stack-soc}"
RTL=rtl/common/fifo_sync.sv
OUT=reports/synthesis/fifo_sync
mkdir -p "$OUT"
command -v yosys >/dev/null || { echo 'ERROR: yosys not on PATH' >&2; exit 1; }
[[ -f "$RTL" ]] || { echo "ERROR: missing $RTL" >&2; exit 1; }
{
  echo "Generated (UTC): $(date -u +%FT%TZ)"
  echo "Production source: $RTL"
  sha256sum "$RTL"
  yosys -V
} > "$OUT/run_info.txt"
# Each design uses an independent Yosys process to prevent parameter contamination.
for cfg in '8 1' '8 4' '8 5' '8 16' '32 16'; do
  read -r W D <<< "$cfg"
  tag="w${W}_d${D}"
  echo "=== FIFO DATA_WIDTH=$W DEPTH=$D ==="
  # First pass retains memory abstractions for memory inference inspection.
  yosys -Q -T -l "$OUT/${tag}_memory.log" -p "
    read_verilog -sv $RTL
    hierarchy -check -top fifo_sync -chparam DATA_WIDTH $W -chparam DEPTH $D
    proc
    opt
    memory_collect
    check -assert
    stat
    write_json $OUT/${tag}_memory.json
  " > /dev/null
  # General synthesis expands register-array storage into generic logic/FFs.
  yosys -Q -T -l "$OUT/${tag}_generic.log" -p "
    read_verilog -sv $RTL
    hierarchy -check -top fifo_sync -chparam DATA_WIDTH $W -chparam DEPTH $D
    synth -top fifo_sync
    check -assert
    stat
    write_json $OUT/${tag}_generic.json
  " > /dev/null
  echo "  memory pass: $OUT/${tag}_memory.log"
  echo "  generic synth: $OUT/${tag}_generic.log"
done
printf '\nReports are under %s\n' "$OUT"
echo 'Inspect Yosys stat sections (last occurrence per file):'
for log in "$OUT"/*_generic.log; do
  echo "----- $log -----"
  sed -n '/=== fifo_sync ===/,$p' "$log" | tail -n 32
done
