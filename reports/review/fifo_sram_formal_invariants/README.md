# SRAM FIFO control: asserted invariant strengthening

Run from your WSL repository, where Yosys, SBY and Z3 are installed:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Formal_Invariants.zip reports/review
    python3 reports/review/fifo_sram_formal_invariants/run.py

The unchanged candidate must still be under reports/review/fifo_sram_v1/rtl. FIFO_REVIEW_ROOT can point to the repository; otherwise the current directory is used. Results go into a fresh reports/formal/fifo_sram_review/control_invariants_* directory. Upload its ZIP whether PASS, FAIL, UNKNOWN or TIMEOUT.

## Reviewed status before this experiment

The uploaded control_pdr_c9wlo5sl archive contains the expected original source hashes and all 17 original assertions in the elaborated depth-4 model (22 total check cells also include four assumptions and one cover). The PDR depth-4 job completed PASS. The depth-16 job timed out at 180 seconds without a counterexample. Depth 256 and the cover jobs were not run because the runner stopped at depth 16. Partial ABC output progress is not signoff.

The initial SMT experiment passed its bounded basecase through step 19 but did not prove induction. Its induction trace admitted an impossible reset history. The subsequent PDR result establishes depth-4 digital control safety under that harness contract; it does not establish payload correctness, analog CDC acceptance or SRAM timing.

## What changes here

All 17 original assertions remain byte-for-byte intact in monitor.svfrag, with a SHA256 guard in the runner. Twenty-five additional assertions describe reset history, the ordered pointer frontiers, their intermediate synchronizer stages, the conservative full flag and read-state ownership. They are proof obligations, never assumptions. There are 42 assertion sites in the instrumented top source. The runner reports actual assertion cells separately from assumptions and covers; synthesis may simplify redundant properties.

Pointer ages are modulo 2*DEPTH, anchored at the current reserved write pointer:

    commit age <= publish age <= write-sync1 age <= write-sync2 age
               <= consume age <= read-sync1 age <= read-sync2 age <= DEPTH

The publication age is at most one reserved word. After the preceding sampled write-clock level is low, the falling-edge commit frontier equals the reservation frontier. The full flag can remain conservatively asserted after a synchronized read update, but deasserted full must imply space. Reset-history implications prevent induction from inventing reset edges without their corresponding reset state. Read-controller state is linked to the outstanding-request monitor, including address protection during WAIT_DATA.

These relations are asserted together with the original capacity, visibility, no-overwrite, request/consume and stalled-output checks. They help the solver prove the relationships needed for unbounded induction rather than rediscovering them through long reachable pointer histories.

Safety jobs use smtbmc --unroll z3 at depths 4, 16 and 256, with an induction depth of 12 and the same 180-second limit. A completed prove-mode PASS includes basecase and induction and is unbounded under the model; reducing the induction window does not convert the job to bounded-only checking. UNKNOWN or TIMEOUT remains unresolved. Separate guided cover jobs at depths 4 and 16 retain the 2:1 write/read clock scenario and depth 320. The cover clock restrictions do not apply to the safety jobs.

## Inputs and implementation preservation

The runner verifies the exact three candidate RTL hashes before execution, saves originals, and instruments separate proof copies. New observation ports connect reset-history flags from the existing wrapper and expose the read-state bits. They are fully driven observations, not new arbitrary inputs. Reversing the instrumentation restores the exact original controller sources. The original wrapper assumptions and storage abstraction remain unchanged.

The production RTL, old flop FIFO, synthesis inputs, timing constraints and physical implementation are not edited. Original proof directories are preserved. This package supersedes neither the reviewed synthesis evidence nor the existing depth-4 proof; it is a new formal experiment.

## Scope and remaining work

Both clocks are arbitrary digital inputs in safety mode and may stop or have coincident edges. Coordinated initial reset stays asserted until both domains see a rising and then falling edge; traffic is blocked during initialization. Independent runtime reset and reset timing are not proved.

The selected macro's falling-edge write commit is represented by a ghost pointer. Read data is unconstrained. This is a control-only abstraction: payload preservation/order, actual SRAM read/write timing, analog collisions, pulse widths, metastability, variable synchronization delay, MTBF/FIT and receiver timing remain outside the model. Standard-cell mapping and macro-aware physical timing remain open. Earlier flop-FIFO timing does not transfer to this SRAM candidate.

## Validation performed before delivery

Verified archived source fingerprints, preserved original monitor, unchanged wrapper assumptions, Python syntax, proof-copy transformation/reversal and ZIP integrity. A separate arithmetic transition checker exercised 1,829,920 abstract cases for the proposed ordered-frontier, publication-age, clock-phase, full-flag and nonempty read-state invariants (exhaustive ordered age combinations at logical depth 4; sampled combinations at 16 and 256). This is a design sanity check, not an HDL formal result. No Yosys/SBY execution was available in this workspace; the user-run jobs still must complete and be reviewed.
