# SRAM FIFO: OpenLane timing cross-check

Run this wrapper from WSL, outside the container:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_OpenLane_STA.zip reports/review
    python3 reports/review/fifo_sram_openlane_sta/run.py

The wrapper launches the already used OpenLane ff5509f AMD64 Docker image and its /build/bin/openroad for capability and timing runs. No interactive container shell is needed. The image must already be present; it is not downloaded automatically. Host Yosys performs only name-preserving serialization of the verified JSON. All inputs to the container are private copies inside the repository, mounted read-only. No placement, routing or design database is saved.

Keep reports/review/fifo_sram_map_equiv_runs/20261210T060653473970Z intact. The same mapped JSON, Liberty files, successful equivalence logs and candidate fingerprints are pinned. The original candidate RTL, mapped Verilog, PDK and constraints remain unchanged.

## Verified state before this cross-check

- Digital control safety passed at logical depths 4, 16 and 256, with 46 assertions at each depth.
- Watched-bit payload safety passed at all three depths with 17 payload assertions and checked, non-circular control dependencies. Guided payload/full-drain covers passed at depths 4 and 16.
- Standard-cell mapping and controller/SRAM-interface equivalence passed at all three depths. The designs retain one 32x256 SRAM macro and contain 59/75/107 flip-flops and 190/241/346 total cells respectively. No excluded cells are used.
- The latest legacy-STA run completed all 90/102/126 labelled path diagnostics. Every reported timing row was MET. All 64 read-return setup/hold paths per depth used falling-edge macro launch and rising-edge controller capture. Worst read-return setup slack was 6.25362 ns and hold slack 7.60420 ns at each depth.
- Explicit operating-condition and Small wire-load selection completed successfully. The earlier default-condition loader warning was still printed, so the selected model and warning are retained in provenance rather than silently suppressed.

These facts support the stated digital and pre-layout reference-model milestones, not integration/physical signoff. The functional SRAM projection is not a transistor-level memory proof. Only depths 4, 16 and 256 are qualified by these recorded runs; other legal power-of-two parameter values have not been independently verified here. Earlier flop-FIFO physical signoff does not transfer.

## Why use the other toolchain

OpenSTA 2.0.17 did not advertise maximum-capacitance reporting, and both its type summaries and detailed pulse command produced no positive clock-check rows. An empty report cannot establish clock-check coverage. This cross-check uses the existing OpenLane OpenROAD/OpenSTA version and records the actual command capabilities, clock report rows and electrical report availability.

If a clock section still has zero rows, clock_coverage_review_required remains true. Command availability alone is not acceptance. timing_signoff remains false in every summary.

## Abstract views and linking

The wrapper reads these PDK views, copies and hashes them, then links the same mapped design:

- libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef
- libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef
- libs.ref/sky130_sram_macros/lef/sky130_sram_1kbyte_1rw1r_32x256_8.lef

FIFO_PDK defaults to the existing pinned sky130A directory under ~/.ciel. If a view is stored elsewhere, FIFO_TECH_LEF, FIFO_STD_LEF and FIFO_MACRO_LEF can override those paths. A missing view stops the wrapper; an unrelated macro view must not be substituted.

Reading LEF here provides technology and instance-master definitions for OpenROAD linking. It is not a floorplan, placed design, power-network implementation or extracted layout. All cells remain unplaced for this reference analysis.

## Fixed reference model

The clocks retain the existing preliminary 10 ns write and 14 ns read periods at 50% duty cycle. The standard-cell condition is explicitly selected from the pinned library and its metadata is checked against both libraries' nominal process 1, 1.8 V, 25 C. The existing Small wire-load estimate is explicitly selected in top mode. This is estimated wiring, not zero wire delay or extracted RC. Clock networks/root transitions remain ideal.

No external setup/hold, I/O arrival times, receiver loads, reset release timing, jitter/skew or clock-uncertainty budgets are invented. Original provisional I/O delays are copied only for traceability, not adopted as approved integration budgets. Gray crossing max references use the existing source periods; only corresponding first-stage crossing hold checks are excepted. No blanket asynchronous clock grouping is applied.

The macro's scalar requirements are recorded separately: both clocks require high/low pulses at least 0.8955 ns and period at least 1.791 ns in the supplied TT model. The reference 5/5 ns write and 7/7 ns read waveforms exceed these scalars. This arithmetic is not propagated-clock, jitter or duty-distortion acceptance.

## Results and next acceptance conditions

The same per-bit macro return, CDC crossing/interstage, macro address and local-domain reports are retained. Full clock pulse/period sections and electrical checks are archived for review. The summary reports path coverage, missing cases, errors, read setup/hold slacks, recognized falling launches, model selection, command availability and clock row counts. Tcl errors abort the body; modern [ERROR ...] log lines are independently rejected.

Review the resulting ZIP before declaring pre-layout reference checks complete. Receiver/loading/clock budgets, physical extracted timing, additional correctly characterized macro corners, numerical MTBF and reset guarantees remain integration conditions. Actual physical work will require a floorplan accommodating the 479.78 x 397.5 um macro, clock construction, power connectivity, routing, extraction and appropriate physical verification.

## Local validation

Checked Python syntax and wrapper/configuration handling with mock Docker/Yosys/STA commands. The tests exercise read-only mounting, image selection, abstract-view provenance, library metadata parsing, Tcl loop counts and error/missing-path rejection. They supply no real timing paths and cannot produce a real timing acceptance result. This OpenLane cross-check has not been executed locally.
