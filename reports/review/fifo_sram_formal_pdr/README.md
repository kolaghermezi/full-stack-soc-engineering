# SRAM FIFO independent-clock control proof experiment

This package targets the exact three RTL files used for the nine passing SRAM simulations and the structural synthesis results dated 20261210T043345992600Z. It creates isolated copies under reports/formal/fifo_sram_review and modifies no candidate RTL, baseline FIFO, constraints, or implementation.

Run from WSL with Yosys, SBY and Z3:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Formal_PDR.zip reports/review
    python3 reports/review/fifo_sram_formal_pdr/run.py

If FIFO_REVIEW_ROOT is unset the current directory is the repository root. If set it must point to this repository.

## Why this rerun changes the safety engine

The uploaded control_pouw90f_ run returned UNKNOWN, not PASS or a reachable counterexample. The SMT basecase checked steps 0 through 19 successfully. Induction failed because its arbitrary initial state did not preserve the reset history recorded by the harness.

The induction trace starts with initialized=0, wr_rise_seen=1, wr_reserve_bin=2 and f_committed=3. The write clock remains low while wr_fall_seen becomes 1. Later, reset release leaves f_committed=3 even as wr_reserve_bin resets to 0. Starting from the actual initial values, a falling edge counted after a reset rising edge would have reset f_committed to 0. This particular trace is therefore not a reachable failure witness.

This rerun changes the safety engine from smtbmc --unroll z3 to abc pdr. PDR starts from the initialized transition system and searches for an inductive invariant. It avoids relying on the incomplete fixed-depth induction hypothesis used in the previous run. This is not a promise of convergence: a new timeout or UNKNOWN remains unresolved.

The monitor, wrapper, storage abstraction, RTL fingerprints, safety properties and clock/reset assumptions are byte-for-byte unchanged. No assertion is removed or converted into an assumption. Timeouts remain 180 seconds per task. Cover jobs retain smtbmc --unroll z3. Fresh output folders preserve the original results.

## Evidence already reviewed

| Logical depth | SRAM macros | Generic flip-flop cells | Top cells |
|---|---:|---:|---:|
| 4 | 1 | 59 | 148 |
| 16 | 1 | 75 | 190 |
| 256 | 1 | 107 | 279 |

All three archived source hashes match the simulated candidate. Netlist inspection confirms the selected 32x256 SRAM macro, no inferred memories, clock0 connected to wr_clk, clock1 to rd_clk, active-low write control tied low and all four byte masks tied high. Synthesis console logs contain no warnings. This is generic structural synthesis, not technology mapping or timing acceptance.

## Experiment

ABC PDR safety jobs with arbitrary clocks use logical depths 4, 16 and 256. They check bounded occupancy, conservative writer capacity, falling-edge commit ownership, publication not ahead of commit, read visibility not ahead of publication, no accepted write into a full FIFO, read requests/delivery only for committed visible words, no write to an address currently requested/held by the reader, one outstanding read, request-address preservation and stalled-output stability.

No previously proved lemma is assumed. Both clocks are unconstrained digital inputs and can stop, vary their rates or have coincident edges. Initial coordinated reset remains asserted until both domains have sampled a rising edge and then a falling edge; traffic is disabled during this initialization. There is no runtime reset in this proof contract. This proves neither safe asynchronous reset release nor independent live reset. System integration must supply reset setup/hold and clock operation during reset/flush.

The separate cover jobs at depths 4 and 16 impose a 2:1 write/read clock ratio and fill-then-drain stimulus. Their witnesses establish reachability of full, delivery and empty for that scenario only. They do not restrict the independent-clock safety proofs. No full-depth-256 cover is attempted.

Storage is deliberately abstracted to unconstrained read data. The exact read controller remains in the proof. This abstraction supports control/stall properties but cannot establish SRAM payload correctness, data ordering, macro collision timing, or memory retention. The falling-edge committed pointer models the selected macro's digital write-commit event; it does not model analog settling time.

The two pointer synchronizers are the implemented ideal digital flip-flop chains. Analog metastability, arbitrary synchronization delay, recovery/removal, bus skew, numerical MTBF/FIT, jitter and pulse-width limits are outside this proof.

## Remaining acceptance work

1. Review PASS results, actual property cells and cover traces; a timeout is unresolved, not a failure counterexample or a pass.
2. Prove payload preservation and delivery order using a separate memory model and explicit dependencies; do not reuse the old flop-FIFO proof as SRAM evidence.
3. Map controller logic to the standard-cell library while retaining the selected macro as a black box, then verify the mapped candidate.
4. Perform macro-aware STA, including rising-edge requests, falling-edge read launch to next rising-edge controller capture, delayed write publication, min pulse widths, setup/hold, loading and clock uncertainty. Use the selected macro's characterized library; do not borrow corners from a differently named macro.
5. Floorplan with room for the 479.78 x 397.5 um macro, then route, extract and repeat physical CDC/electrical/timing checks. Existing flop-FIFO timing does not transfer.

This package was checked for Python syntax, source fingerprints, generated file layout and ZIP integrity here. HDL formal execution requires your WSL tools. No formal result is claimed before those runs complete and are reviewed.
