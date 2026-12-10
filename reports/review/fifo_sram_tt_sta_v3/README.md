# SRAM FIFO: explicit reference model and clock checks

Run in WSL:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_TT_STA_v3.zip reports/review
    python3 reports/review/fifo_sram_tt_sta_v3/run.py

Keep reports/review/fifo_sram_map_equiv_runs/20261210T060653473970Z intact. This package uses the same pinned mapped JSON/netlists and Liberty copies. Candidate RTL, original mapped Verilog, existing constraints and PDK files remain unchanged. Results are written under a new fifo_sram_tt_sta_runs timestamp directory.

## Reviewed preceding results

The uploaded v2 archive contains complete path diagnostics at all three logical depths: 90, 102 and 126 individually labelled reports, no missing paths and no Tcl errors. All 192 macro read-return reports across the three depths show falling rd_clk launch and rising rd_clk capture. Every reported timing row is MET. Per depth, worst read-return setup slack is 6.25362 ns and hold slack is 7.60420 ns.

| Depth | Worst internal wr setup | Worst internal wr hold | Worst internal rd setup | Worst internal rd hold |
|---|---:|---:|---:|---:|
| 4 | 8.27233 ns | 0.38871 ns | 6.25362 ns | 0.36785 ns |
| 16 | 8.34041 ns | 0.40083 ns | 6.25362 ns | 0.36602 ns |
| 256 | 8.04238 ns | 0.40207 ns | 6.25362 ns | 0.36785 ns |

These are reference-model diagnostics, not physical or integration signoff. The previous description of the wiring model as zero-wire was inaccurate for OpenSTA 2.0.17: its default library wire-load model is active. Small nonzero net delays in the raw reports reflect that estimate.

## Why this run is needed

1. The standard Liberty specifies default_operating_conditions before declaring its operating_conditions group. The old reader warned that the default was not found. The group and the nominal metadata exist, but the warning alone does not establish the effective selected condition.
2. The library declares default_wire_load Small and mode top. The estimate must be recorded explicitly; it is not extracted RC and not zero wiring.
3. Empty report_check_types pulse-width/minimum-period sections do not establish that healthy checks were positively reported.
4. OpenSTA 2.0.17 does not advertise max-capacitance reporting. No capacitance acceptance can be inferred from its absent report.

## Explicit model selection

The helper parses the pinned Liberty text and verifies that standard-cell operating_conditions and both libraries' nominal values agree: process 1, voltage 1.8 V and temperature 25 C, with ns time units. The script then explicitly invokes set_operating_conditions using the existing library/condition name after linking. A failed selection must abort or be rejected by the error parser. It does not suppress the earlier reader warning or rewrite library metadata.

The existing Small wire-load model is explicitly selected in top mode. No cell delay/constraint table is changed. Printed MODEL_SELECTED and WIRE_MODEL_SELECTED records accompany the reports, and the summary records whether these selections completed. The original default-condition warning remains visible for review; it is not silently erased.

The preliminary reference clocks remain wr=10 ns and rd=14 ns at 50% duty cycle. Clock networks and root transitions remain ideal. No external input/output timing, receiver load, reset timing, clock uncertainty, jitter or skew budgets are invented. The old provisional 2 ns external delays are retained only in a copied source SDC for traceability and are not applied as approved budgets.

## Positive clock coverage

Where available, report_pulse_width_checks -verbose is called directly on every mapped flip-flop clock pin and both macro clock pins. This provides a separate detailed report instead of treating an empty type summary as positive coverage. Availability of the command does not by itself prove that each Liberty check was recognized; the raw output must still be reviewed.

The selected macro's scalar clock requirements are also extracted independently into library_contract.json. Both clk0 and clk1 specify minimum high pulse 0.8955 ns, minimum low pulse 0.8955 ns and minimum period 1.791 ns. Under the reference waveforms:

| Clock | Reference high/low | Scalar high/low margin | Scalar period margin |
|---|---:|---:|---:|
| wr_clk | 5 / 5 ns | 4.1045 / 4.1045 ns | 8.209 ns |
| rd_clk | 7 / 7 ns | 6.1045 / 6.1045 ns | 12.209 ns |

These arithmetic comparisons use the supplied TT scalar constraints. They are not propagated-clock, duty-distortion, jitter or physical acceptance. Real integration clocks must satisfy the requirements with the actual uncertainty and pulse-width limits included. No timing tables from a differently named SRAM are substituted.

## Remaining diagnostic scope

The same 90/102/126 path reports are retained, including all 32 read setup and 32 read hold paths per depth, Gray crossings, synchronizer interstage paths, macro address examples and local clock-domain examples. Only first-stage asynchronous crossing hold is excepted. No blanket asynchronous clock grouping is added.

The original mapped design remains intact. A private name-preserving Verilog serialization is emitted from verified JSON for STA. Tcl errors abort the diagnostic body, and Error:/FATAL: lines independently invalidate completeness. Missing cases cannot be supplied by unrelated later slack text. Report completeness and positive slack never set timing_signoff true.

Max-capacitance reporting remains explicitly unavailable in this old STA tool. Receiver loading, arrival/setup/hold budgets, reset release, uncertainty and physical routed RC remain unqualified. Analog CDC/MTBF targets and technology characterization are integration requirements. Earlier flop-FIFO physical signoff does not qualify this SRAM implementation.

## Checks before delivery

Parsed the actual supplied libraries, checked their nominal metadata and scalar clock limits, checked Python syntax and ran Tcl/configuration/error-parser tests with mock commands. The tests exercise all 90/102/126 labelled paths, the legacy electrical flag spelling and the explicit model-selection commands, while intentionally providing no timing data so completeness must be rejected. No real STA calculation was performed locally; this new model-selection run must be executed and reviewed.
