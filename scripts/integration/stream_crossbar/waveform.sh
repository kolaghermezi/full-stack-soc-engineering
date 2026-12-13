#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
cd "$root"

ni=${1:-2}
no=${2:-2}
width=${3:-32}
seed=${4:-1}

for value in "$ni" "$no" "$width" "$seed"; do
    if [[ ! "$value" =~ ^[0-9]+$ ]]; then
        printf 'Arguments must be nonnegative integers.\n'
        exit 1
    fi
done

command -v iverilog >/dev/null
command -v vvp >/dev/null

mkdir -p reports/integration/stream_crossbar
wave_run=$(mktemp -d \
    "$root/reports/integration/stream_crossbar/waveform_XXXXXX")

cat > "$wave_run/wave_dump.sv" <<'SV'
`timescale 1ns/1ps
module stream_crossbar_wave_dump;
    string target;
    initial begin
        if (!$value$plusargs("wave=%s", target))
            $fatal(1, "Missing waveform output path");
        $dumpfile(target);
        $dumpvars(0, tb_stream_crossbar_system.dut);
    end
endmodule
SV

iverilog -g2012 -Wall \
    -s tb_stream_crossbar_system \
    -s stream_crossbar_wave_dump \
    "-Ptb_stream_crossbar_system.INPUTS=$ni" \
    "-Ptb_stream_crossbar_system.OUTPUTS=$no" \
    "-Ptb_stream_crossbar_system.DATA_WIDTH=$width" \
    "-Ptb_stream_crossbar_system.SEED=$seed" \
    -o "$wave_run/test.vvp" \
    rtl/common/register_slice.sv \
    rtl/common/stream_crossbar.sv \
    rtl/integration/stream_crossbar_system.sv \
    tb/integration/tb_stream_crossbar_system.sv \
    "$wave_run/wave_dump.sv" \
    > "$wave_run/compile.log" 2>&1 || {
        cat "$wave_run/compile.log"
        exit 1
    }

vvp "$wave_run/test.vvp" -fst \
    "+wave=$wave_run/wave.fst" \
    | tee "$wave_run/simulation.log"

test -s "$wave_run/wave.fst"
printf '\nWaveform: %s\n' "$wave_run/wave.fst"
printf 'Open this file in GTKWave.\n'
