# SRAM FIFO: remaining control jobs

Run in WSL from the repository root:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Control_Remaining.zip reports/review
    python3 reports/review/fifo_sram_control_remaining/run.py

Keep the existing reports/formal/fifo_sram_review/control_invariants_vioobgir directory and reports/review/fifo_sram_v1/rtl intact. This runner requires those reviewed inputs; it does not regenerate the proof from an older unpatched package. If FIFO_REVIEW_ROOT is set, it must identify this repository.

## Evidence verified from the uploaded archive

| Logical depth | Basecase | Induction | Overall |
|---|---|---|---|
| 4 | PASS | PASS, at step 10 | PASS |
| 16 | PASS | PASS, at step 10 | PASS |
| 256 | PASS through step 11 | Solver stalled at step 10 | TIMEOUT |

Each elaborated model contains 46 assertions, four assumptions and one cover. Their proof sources match across all three depths. The three original RTL fingerprints match the simulated and structurally synthesized candidate. The completed depth-4 and depth-16 jobs are unbounded control proofs under the recorded digital model and reset contract, not payload or physical timing signoff. The depth-256 timeout produced no counterexample and establishes no unbounded result.

## New work

This continuation runs only:

1. Guided fill/full/drain cover at depth 4, using smtbmc --unroll z3, depth 320.
2. The same cover at depth 16.
3. The full strengthened depth-256 safety model, using abc pdr.

All tasks keep the 180-second timeout. The PDR safety job uses every existing assertion and the same arbitrary-clock assumptions. It changes proof algorithm; it does not assume an unproved lemma, reduce logical depth, or remove a property. Convergence is not guaranteed. The cover jobs impose their existing 2:1 clock scenario only in cover mode. They do not impose that ratio on the safety proof.

The runner checks hashes of the prior proof records and all source snapshots, copies the exact reviewed proof sources to a fresh control_remaining_* directory, and retains the two completed proof jobs. It does not rerun depths 4 or 16. Each remaining job runs independently even if another is unresolved; no failed result becomes an assumption for another job. A cover PASS additionally requires a VCD witness. The results ZIP includes the retained proofs, new task logs, source snapshots, provenance and summary.

Candidate RTL and constraints are not modified. Source and candidate hashes are checked again after execution. Existing result directories remain unchanged.

## Scope

This is digital control verification with ideal two-stage pointer sampling and an unconstrained read-data abstraction. It covers occupancy, reservation/commit/publication/read ownership, address protection and stalled-output stability. Coordinated initial reset must be sampled in each domain before release; independent runtime reset is outside this contract. Arbitrary safety clocks may stop or have coincident edges, so no eventual-delivery claim is made without clock and traffic fairness.

Payload correctness/order, the selected macro's analog timing and collision behavior, metastability/MTBF, reset release timing, clock uncertainty, standard-cell mapping and physical implementation remain separate work. Existing flop-FIFO results do not qualify this SRAM candidate.

## Validation here

Verified the uploaded PASS statuses, both successful basecase/induction logs, source hashes and property counts. Checked Python syntax and exercised configuration generation, unchanged-input guards, retained-proof copying, multi-job failure handling and ZIP packaging with deliberately failing local tool stubs. Those runner checks produced no EDA proof result. Actual cover and PDR runs require the user's WSL tools.
