#!/usr/bin/env bash
# Section 12: optional standard-cell mapping with a user-supplied SKY130 Liberty.
set -euo pipefail
if [[ $# -lt 1 ]]; then
  echo "Usage: $0 /absolute/path/to/sky130_fd_sc_hd__tt_025C_1v80.lib [repo_root]" >&2
  echo 'Use a verified, uncompressed .lib from your installed SKY130 PDK.' >&2
  exit 2
fi
LIB=$(realpath "$1")
[[ -f "$LIB" ]] || { echo "ERROR: no Liberty at $LIB" >&2; exit 1; }
cd "${2:-$HOME/ca_soc_engineering/full-stack-soc}"
RTL=rtl/common/fifo_sync.sv
OUT=reports/synthesis/fifo_sync/sky130_clean
mkdir -p "$OUT"
for cfg in '8 4' '8 5' '32 16'; do
  read -r W D <<< "$cfg"
  tag="w${W}_d${D}"
  echo "Mapping $tag with $LIB"
  yosys -Q -T -l "$OUT/${tag}_mapped.log" -p "
    read_verilog -sv $RTL
    hierarchy -check -top fifo_sync -chparam DATA_WIDTH $W -chparam DEPTH $D
    synth -top fifo_sync -noabc
    dfflibmap -liberty $LIB
    abc -liberty $LIB -dont_use sky130_fd_sc_hd__lpflow_*
    read_liberty -lib $LIB
    clean
    check -assert
    stat -liberty $LIB
    write_verilog -noattr $OUT/${tag}_mapped.v
    write_json $OUT/${tag}_mapped.json
  " > /dev/null
  echo "  saved: $OUT/${tag}_mapped.log"
done
printf 'Mapping complete. These reports are NOT placed/routed timing or area signoff.\n'
