# SRAM FIFO structural synthesis checkpoint

The actual nine Icarus 12 simulations passed at logical depths 4/16/256 and periods 10/14, 18/8 and 8/18 ns. Source snapshots match their recorded hashes. Each simulation has the installed macro's inherited-timescale warning; the package's preceding SystemVerilog sources explicitly specify 1ns/1ps. This is a known simulation-model warning, not a clean-warning claim or physical timing result. The timestamp DeprecationWarning in the prior runner is unrelated to HDL execution. This runner uses timezone-aware UTC timestamps.

Run in Ubuntu/WSL after extracting FIFO_SRAM_Synth.zip into reports/review:

```
python3 reports/review/fifo_sram_synth/run.py
```

It validates the exact three simulated candidate RTL files and matching macro Liberty, then creates isolated generic Yosys synthesis jobs at depths 4,16,256. It does not edit production RTL, the candidate source, PDK files or accepted SDC.

The installed SRAM Verilog model is deliberately NOT synthesized: it contains behavioral delays, and lowering it as ordinary HDL would misrepresent physical SRAM. The exact matching Liberty is imported as a black box. Guards require exactly one selected macro, no inferred storage memories in the flattened control top, distinct clock-port wiring, full-word writes, and fewer than 256 generic flip-flop cells. This loose FF bound detects accidental RAM-to-FF replacement; it is not an exact expected FF count or formal proof. JSON and Verilog outputs plus Yosys logs are archived.

Return fifo_sram_synth_results_<timestamp>.zip. This stage establishes macro retention and structurally synthesizable control only. It does not map the control to SKY130 cells or certify SRAM timing/area/power. Formal must separately cover reservation/publication across the falling-edge commit, collision avoidance and watched payload correctness. Physical timing must check the falling-read-edge to next rising output-capture path, clock pulse widths/duty cycle, write completion before publication, macro setup/hold and actual matched TT views. Previous flop-based FIFO signoff and output load ratings do not transfer.

Local validation of this package is limited to Python syntax and input SHA matching. Yosys is not installed in the authoring environment; do not mark synthesis PASS before examining the resulting jobs.
