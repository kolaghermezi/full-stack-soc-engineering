# SRAM FIFO: TT internal timing diagnostics

Run in WSL, where the mapping inventory found /usr/bin/sta:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_TT_STA_v2.zip reports/review
    python3 reports/review/fifo_sram_tt_sta_v2/run.py

Keep reports/review/fifo_sram_map_equiv_runs/20261210T060653473970Z intact. Its mapped JSON/netlists, equivalence logs and copied Liberty libraries are pinned by hash. Candidate RTL remains under reports/review/fifo_sram_v1/rtl. FIFO_REVIEW_ROOT defaults to ~/ca_soc_engineering/full-stack-soc. No additional PDK material is needed for this standalone Liberty/netlist analysis.

## Verified mapped milestone

| Logical depth | SRAM instances | Mapped flip-flops | Total cells | Equivalence cells proven |
|---|---:|---:|---:|---:|
| 4 | 1 | 59 | 190 | 389 |
| 16 | 1 | 75 | 241 | 411 |
| 256 | 1 | 107 | 346 | 455 |

Each equivalence log reports zero unproven cells and successful equivalence. The selected SRAM remains u_storage.u_mem. No excluded standard cells were used. Source inputs were unchanged. The interface-cut proof compares every SRAM input, original FIFO outputs and common arbitrary SRAM responses; it does not re-prove the memory's internal implementation.

The preceding digital control and watched-bit payload proofs passed at all three logical depths under the recorded coordinated-reset, ideal-synchronizer and functional memory-model contracts. Those results do not establish numerical MTBF, analog memory behavior or physical timing.

## Analysis conditions

Only TT 1.8 V, 25 C is analyzed, using the selected macro's TT library and the matched HD TT library from mapping. The new isolated reference_clocks.sdc extracts the existing preliminary wr_clk=10 ns and rd_clk=14 ns periods with their default 50% duty cycle. The original SDC is copied for traceability and never sourced or modified. In particular, its provisional 2 ns external I/O delays are not treated as approved receiver budgets.

Clock networks and root transitions remain tool-default ideal. Wire parasitics are absent. No external receiver setup/hold, input arrival times, output loads, clock jitter/skew or clock-uncertainty budgets are assigned. Internal library input capacitances are present, but external load and route capacitance are unqualified. Reported slack is therefore a diagnostic result under this reference model, not an integration budget or signoff.

The nominal read high/low phases are each 7 ns. The macro's falling-edge output launch must be recognized in the detailed read-return reports and compared against the next rising-edge controller capture. A source pin is not simply assigned a fabricated input delay. Pulse width and minimum period constraints are reported where supported by the installed STA version.

## Reports

The runner resolves actual mapped Q-driver cells for the synchronizer vectors and all 32 output capture registers. It verifies their clock connections and vector widths before generating pin constraints or reports. It links the intact SRAM macro, not the interface-cut model.

For each logical depth it emits:

- 32 macro-output-to-capture setup reports and 32 hold reports, with explicit per-bit case labels.
- A max-delay report for every Gray-pointer source-to-first-stage crossing.
- Setup and hold reports for every first-to-second synchronizer stage.
- Macro address setup/hold examples for each SRAM port and worst internal setup/hold examples for both clock domains.
- check_setup coverage, clock pulse-width/minimum-period reports where supported, and max-slew/max-capacitance violations.

| Logical depth | Expected individually labelled path reports |
|---|---:|
| 4 | 90 |
| 16 | 102 |
| 256 | 126 |

The Gray crossing max-delay references use the existing preliminary source-clock periods (10 ns wr-to-rd, 14 ns rd-to-wr). Only corresponding asynchronous first-stage hold paths are excepted. Interstage setup/hold remains active. No blanket asynchronous clock-group exception is applied. These constraints do not constitute routed bus-skew/coherency or MTBF acceptance. If -ignore_clock_latency is unavailable, its omission is valid only for this zero-latency ideal-clock diagnostic; it must be revisited with propagated clocks.

The parser reports actual path coverage, missing paths, timing violation rows, falling-edge launch recognition and separate worst read setup/hold slacks. Every case has an explicit end marker so unrelated later reports cannot fill a missing path. Pulse/period command availability is recorded separately. A diagnostic_complete result means the labelled path reports were produced, not that pulse constraints exist in the library or that all timing passed. Raw clock reports still require review. timing_signoff is always false.

## What remains after these diagnostics

External input/output and reset timing budgets, load limits and clock uncertainty must remain explicit integration requirements until supplied. Macro-aware post-placement/routed setup/hold and pulse checks need real clock insertion, duty-cycle/uncertainty limits and extracted wiring. Only the selected macro's supplied TT corner is qualified as an input; libraries for a differently named SRAM cannot substitute for missing corners. Floorplanning must accommodate the 479.78 x 397.5 um macro. CDC physical constraints, numerical MTBF and reset-release guarantees remain separate acceptance work.

No production RTL, prior mapped netlist or existing constraints are modified. Results and their private reference SDC are written to a new reports/review/fifo_sram_tt_sta_runs timestamp directory and ZIP.

## Validation before delivery

Python syntax and pin resolution were checked against the actual mapped JSON. Tcl scripts were exercised with mock commands to verify syntax, loop counts and version-dependent branches. Tests intentionally supplied no timing paths and confirmed that all 90/102/126 cases were rejected as missing, including when unrelated later slack text was present. Those tests performed no STA calculations. Real timing execution requires the WSL sta run and review of the returned archive.

## Version 2 compatibility corrections

The first diagnostic exposed a mismatch between private JSON instance names and automatically renamed Verilog instance names. This version uses Yosys read_json followed by write_verilog -noattr -norename to produce a private STA-only serialization. The original reviewed mapped Verilog is copied separately and never edited; no synthesis or logic transformation is rerun. All pin manifests refer to the names preserved in this serialization.

OpenSTA 2.0.17 uses -max_transition/-all_violators and does not advertise the newer -max_slew/-max_capacitance flags. The new script adapts to supported flags and explicitly records unavailable capacitance reporting. The diagnostic body is wrapped in a catch that exits on Tcl errors, and the parser independently rejects Error:/FATAL: log lines even when a completion marker appears.

The logs also warned that the standard library's default operating condition was not found, although the copied Liberty contains the named operating_conditions group and TT nominal values. This warning is retained and flagged as operating_condition_warning; its cause and effective PVT selection still require review. No library operating conditions are silently rewritten, and the diagnostic results are not promoted to TT or physical signoff on the basis of file names alone.

Version-2 tests additionally exercised the actual legacy flag spelling, rejection of unsupported flags and immediate termination after a deliberately missing pin. The local serializer was a stub for orchestration checks; actual Yosys name-preserving export and real STA remain user-run checks.
