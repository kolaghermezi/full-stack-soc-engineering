# SRAM FIFO: standard-cell mapping and interface equivalence

Save this package under reports/review and run with the OpenLane Yosys toolchain (or the existing WSL Yosys installation with the same PDK paths):

    python3 -m zipfile -e "$FIFO_REVIEW_ROOT/reports/review/FIFO_SRAM_Map_Equiv.zip" "$FIFO_REVIEW_ROOT/reports/review"
    python3 "$FIFO_REVIEW_ROOT/reports/review/fifo_sram_map_equiv/run.py"

If running directly in WSL and FIFO_REVIEW_ROOT is unset, use:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Map_Equiv.zip reports/review
    python3 reports/review/fifo_sram_map_equiv/run.py

The runner defaults FIFO_REVIEW_ROOT to ~/ca_soc_engineering/full-stack-soc and FIFO_PDK to the existing pinned sky130A installation under ~/.ciel. Keep reports/formal/fifo_sram_review/payload_watched_bit_05_6692n intact. It supplies the validated proof dependencies. The candidate must remain under reports/review/fifo_sram_v1/rtl. Existing restricted-synthesis cell exclusions are read from reports/synthesis/fifo_async_review/excluded.cells. Nothing in those locations is modified.

## Accepted formal milestone and limits

The uploaded payload archive contains successful basecase and induction at logical depths 4, 16 and 256: 17 watched-bit payload assertions, 50 assumptions in each safety job. Those assumptions consist of 46 previously proved control properties and four original environment assumptions. All three retained control proofs completed independently with 46 assertions, under the same reset/clock contract and arbitrary read data. This is a non-circular dependency chain. Original RTL hashes match the simulated and structurally synthesized candidate.

Depth-4 and depth-16 payload cover jobs reached both cover statements, with 54 assumptions including four guided-scenario assumptions. The watched-delivery traces were inspected and show consumption of the selected transaction with the expected selected bit. The displayed witness examples choose slot 0, bit 0; the safety proof quantifies over arbitrary constant bit/address and arbitrary selected accepted write. Depth-256 cover was not run.

The milestone supports digital control and watched-transaction payload safety under the reviewed functional memory projection, coordinated initial reset and ideal pointer synchronizers. It does not establish arbitrary-clock liveness, independent runtime reset, analog metastability/MTBF, transistor memory behavior or physical timing. The projected memory retains the return bit until another enabled falling read edge; timing validity at the actual next rising capture edge is still a separate integration obligation.

## Mapping work

For logical depths 4, 16 and 256, the runner:

1. Checks candidate RTL and formal proof-record hashes/statuses.
2. Loads the selected sky130_sram_1kbyte_1rw1r_32x256_8 TT 1.8 V, 25 C Liberty as a black box. The SRAM behavioral Verilog is not synthesized.
3. Copies the original synthesis exclusion list and filters exactly those cell groups from the SKY130 HD TT standard-cell library. Remaining Liberty cell text is preserved. Library and exclusion hashes are recorded.
4. Creates a generic synthesis checkpoint, maps registers with dfflibmap and combinational logic with abc, and checks that no internal generic cells or inferred memories remain.
5. Audits one preserved SRAM instance, direct wr_clk/rd_clk connections, active-low write control tied low, all byte masks enabled, allowed cell usage and a plausible register count.
6. Proves equivalence of the original generic controller/wrapper and the mapped controller/wrapper using the memory interface cut described below.

The actual mapped product is depthN/fifo_async_sram_mapped.v, with its original SRAM instance and original top-level interface. The cut models are verification-only artifacts. Passing an equivalence job does not promote the mapped product to timing/physical signoff.

## SRAM interface cut and equivalence scope

In isolated gold/gate verification copies, the single SRAM instance is removed. Each of its two output buses becomes a shared arbitrary primary input, with the same name on gold and gate. Every input pin to the SRAM becomes an observed output: both clocks, enables, write polarity, masks, addresses and write data. All original FIFO outputs remain observed.

This is a conservative controller/interface check: it must match for any common SRAM response sequence, and all macro input sequences must also match. The SRAM function is not assumed to be constant and the macro is not treated as two independent unrelated black boxes. Combined with the same macro implementation on both sides, this checks that mapping preserved the surrounding logic and its interface. It does not prove the analog macro implementation or its Liberty characterization.

The gate proof uses behavioral functions/sequential models read from the same filtered standard-cell Liberty. Remaining unresolved sky130 cell instances cause the proof script to fail. equiv_status -assert and the explicit success marker are required. A failure or incomplete job is archived for inspection.

## Timing is the next stage

This package stops after mapping and equivalence. If OpenROAD is available it records command help/version information for the subsequent macro-aware STA scripts. It does not invent receiver setup/hold, output load, jitter/skew or clock-uncertainty budgets, apply new SDC constraints, or modify the earlier implementation.

Next-stage STA must use the selected macro's falling-edge read launch to next-rising-edge capture, input setup/hold, pulse widths and clock duty cycle; it must also audit CDC exceptions and write-publication timing. Placement, routing and extraction need a floorplan larger than the 479.78 x 397.5 um macro. Only the selected macro's TT 1.8 V, 25 C library has been supplied; corners belonging to a differently named macro cannot be substituted. Earlier flop-FIFO physical results do not transfer.

## Checks before delivery

Checked Python syntax, cell-group filtering with nested/quoted/commented Liberty text, the memory-cut transformation against the actual generic synthesis snapshots at all three depths, input provenance and runner failure/archive behavior using deliberate local tool stubs. No EDA mapping or equivalence was executed in this workspace; the user-run results still require review.

Command references: https://yosyshq.readthedocs.io/projects/yosys/en/0.40/using_yosys/synthesis/techmap_synth.html and https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/search/Search.tcl
