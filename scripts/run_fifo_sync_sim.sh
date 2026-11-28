#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p reports/simulation/fifo_sync
for item in "8 1" "8 4" "8 5" "8 16" "32 16"; do
  read -r width depth <<<"$item"
  exe="reports/simulation/fifo_sync/w${width}_d${depth}.vvp"
  iverilog -g2012 -Wall \
    -s tb_fifo_sync \
    -Ptb_fifo_sync.DATA_WIDTH="$width" \
    -Ptb_fifo_sync.DEPTH="$depth" \
    -o "$exe" \
    rtl/common/fifo_sync.sv tb/fifo_sync/tb_fifo_sync.sv
  for seed in 1 42 12345; do
    log="reports/simulation/fifo_sync/w${width}_d${depth}_seed${seed}.log"
    echo "Running WIDTH=$width DEPTH=$depth SEED=$seed"
    vvp "$exe" "+SEED=$seed" +CYCLES=2000 > "$log" 2>&1 || {
      cat "$log"
      exit 1
    }
    grep -E '^COVER|^PASS' "$log"
    grep -q '^PASS fifo_sync ' "$log" || { echo "Missing PASS marker in $log"; exit 1; }
  done
done
echo "PASS: all 15 FIFO simulator configurations/seeds"
