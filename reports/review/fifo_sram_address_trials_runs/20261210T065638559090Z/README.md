# SRAM FIFO: isolated address-buffer trials and clock-check calibration

Run in WSL, outside Docker:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Address_Trials.zip reports/review
    python3 reports/review/fifo_sram_address_trials/run.py

Keep reports/review/fifo_sram_tt_sta_runs/20261210T063858549876Z intact. Its mapped JSON, name-preserving Verilog, Liberty libraries, LEFs and model metadata are pinned inputs. The wrapper uses the same cached OpenLane image and mounts the repository read-only inside each timing process. Host Yosys performs private serialization and equivalence checks. No PDK files, RTL, approved netlists or existing constraints are modified. No candidate is automatically promoted.

## Finding from the latest archive

The OpenLane timing run completed all 90/102/126 labelled paths with no reported setup/hold violations. All macro return paths used falling-edge launch/rising-edge capture. Worst read-return setup and hold slacks were 6.22114 ns and 7.63963 ns at every depth. The operating-condition loader warning disappeared, and explicit operating-condition and Small wire-load selection succeeded.

The newly available electrical reports exposed max-slew violations on every active SRAM address input: four pins at depth 4, eight at 16 and sixteen at 256. The limit is 0.04 ns (40 ps), explicitly declared on the macro address buses. The constraint characterization grid also ends at 0.04 ns. Baseline reported address transitions extend to about 0.40 ns, so positive timing slack alone is not acceptance. The limit is not relaxed or waived by this experiment.

The default synthesis exclusions prohibit buf_16 and the clock buffers; they are not used here. The trial cells buf_4, buf_8 and buf_12 must exist in the already filtered library and must have the expected non-inverting A-to-X function.

## Candidate variants

For each logical depth 4, 16 and 256, five variants are tested:

- A single buf_4 on each active address branch.
- A single buf_8.
- A single buf_12.
- A buf_4 followed by buf_12 on each branch.
- A buf_8 followed by buf_12 on each branch.

Only the SRAM addr0/addr1 input connections change. Each new chain branches from its original address net, leaving other loads and logic connections intact. Constant unused upper address bits are untouched. All original non-macro instances, masters and pin connections are preserved exactly; all original SRAM connections other than its two address vectors and all top ports remain unchanged. No pointer or synchronizer register is resized or replaced. Two-stage variants test whether transition regeneration before the final driver helps under the same wire-load estimate; no claim of success is made before execution.

One-stage variants add 4/8/16 buffers, and two-stage variants add 8/16/32, for depths 4/16/256 respectively. Preservation audits and the added-cell/net mapping are archived for every trial.

Every candidate is compared with the original mapped controller using shared arbitrary SRAM response inputs and observed SRAM input pins. The full cell-library behavior is used for the proof, not merely a declared identity assumption. An equivalence failure stops the experiment and is archived. Successful candidates then receive the same internal TT setup/hold, macro-return, CDC/interstage and electrical reports. Timing/electrical violations do not stop the remaining variants.

eligible_reference_trial means equivalence passed, all labelled diagnostic paths were reported, and those reports show no timing or supported electrical violations. It is not physical, multi-corner, receiver-budget or clock acceptance. The summary lists all eligible variants; no original file is replaced and no candidate is selected automatically.

## Separate clock-detector calibration

The preceding clock pulse/period sections were empty even with explicit model selection. The calibration uses the UNREPAIRED depth-16 baseline in four independent processes:

| Profile | Write/read periods | Clock treatment |
|---|---|---|
| reference_ideal | 10 / 14 ns | Ideal |
| short_ideal | 0.2 / 0.2 ns | Ideal |
| reference_wire_propagated | 10 / 14 ns | Propagated through the wire-load estimate |
| short_wire_propagated | 0.2 / 0.2 ns | Propagated through the wire-load estimate |

The short profiles intentionally request 0.1 ns high/low pulses, below the macro's supplied 0.8955 ns scalar minimum, and a period below its 1.791 ns minimum. They are detector tests only. They are not proposed operating points or integration budgets, and their data-path timing violations are not design acceptance failures. Clock violations are counted only within labelled clock sections, excluding the warmup data-path report.

Propagated-clock profiles are another detector/coverage test, not CTS. The Small wire-load model can be highly pessimistic for unbuffered high-fanout clocks; results from that artificial clock network must not be treated as actual routed skew or a demand to repair the real clock tree. Calibration reports preserve all raw output, row counts and error status. Physical clock acceptance remains false for every profile.

The purpose is to distinguish a healthy/violators-only report from missing or ideal-clock-suppressed checks. Empty output in the short profiles still leaves coverage unresolved and must not be called a pass.

## Unchanged reference and remaining requirements

All candidate timing uses the matched TT 1.8 V, 25 C libraries, 10 ns/14 ns ideal reference clocks and explicit Small wire-load estimates. External setup/hold, loads, reset release, jitter/skew, uncertainty and MTBF targets remain unassigned integration requirements. Only the selected macro's supplied TT library is used. Physical placement/routing/extraction and additional correctly characterized corners remain separate work.

The original controller's control, watched-bit payload and mapping-equivalence proof records remain valid for that original checkpoint. A buffered trial transfers functional behavior only after its own equivalence proof; its new delay/slew behavior must be reviewed independently. A clean wire-load trial does not guarantee a clean routed implementation.

## Validation before delivery

Python syntax, buffer-chain connectivity/preservation and the existing-memory interface-cut transformation were checked against actual mapped JSON at all three depths. Runner, Tcl and archive flow are exercised with mock executables, not real EDA calculations. The trials have not yet been executed here. Upload the generated ZIP even if no variant qualifies or a job stops.

The orchestration test exercised all 15 trial variants and four calibration profiles using mock tool responses. Every synthetic trial deliberately contained an electrical violation and was correctly excluded from eligibility. No real equivalence or timing result was generated locally.
