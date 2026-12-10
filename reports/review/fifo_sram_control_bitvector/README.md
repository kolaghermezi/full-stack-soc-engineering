# SRAM FIFO depth-256 control: bitvector SMT attempt

Run in WSL:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Control_Bitvector.zip reports/review
    python3 reports/review/fifo_sram_control_bitvector/run.py

Keep reports/formal/fifo_sram_review/control_remaining_uhq74ok5 intact. Its frozen proof sources, retained safety proofs and cover witnesses are the inputs. Candidate RTL must remain under reports/review/fifo_sram_v1/rtl. The runner checks hashes before starting and writes a new control_bitvector_* directory and ZIP.

## Reviewed evidence

| Logical depth | Unbounded digital control safety | Guided fill/full/drain witness |
|---|---|---|
| 4 | PASS, 46 assertions | PASS, cover step 62 |
| 16 | PASS, 46 assertions | PASS, cover step 222 |
| 256 | Unresolved: SMT induction and PDR timed out | Not attempted |

The two cover traces were inspected: four and sixteen reserved writes respectively, followed by the same number of consumes, FULL observed, delivery observed, and final occupancy zero with no valid output. This demonstrates the guided scenarios, not arbitrary-clock liveness or payload correctness. Safety and cover source hashes match the reviewed snapshots. Candidate input hashes and proof source hashes remain unchanged.

The depth-256 PDR run timed out at 180 seconds with no failure trace. Partial ABC output proofs are not overall acceptance.

## New job

Only depth-256 safety is run, using:

    mode prove
    depth 12
    multiclock on
    timeout 180
    engine: smtbmc --syn --stbv z3

The script changes the solver representation while retaining all 46 assertions, all existing assumptions, logical depth 256, the induction limit 12 and timeout 180. Sources are copied byte-for-byte from the frozen reviewed inputs. The prior safety proofs and both covers are copied into the new archive; they are not rerun. PASS must be a completed prove-mode result with all 46 assertion cells. UNKNOWN, ERROR or TIMEOUT remains unresolved.

SBY documents --syn as a gate-level synthesis/optimization representation and --stbv as a bitvector circuit-state representation. This is an alternative encoding experiment, not a guarantee of convergence. Official reference: https://symbiyosys.readthedocs.io/en/latest/reference.html#smtbmc-engine

## Scope and preservation

The verified depths 4 and 16 cover digital control with ideal pointer synchronizers and an unconstrained read-data abstraction. The reset contract is coordinated initialization with both clocks sampling reset and completing falling edges before release; independent runtime reset is outside this proof. The safety clocks are arbitrary and may stop or have coincident edges. Cover-mode clock ratio restrictions are confined to the cover jobs.

Candidate RTL, timing constraints and physical implementation remain unchanged. Payload preservation/order, analog metastability and MTBF, macro collision timing, setup/hold, pulse width, standard-cell mapping and physical timing are separate open work. Flop-FIFO signoff does not transfer to this SRAM candidate.

## Local checks

Verified proof snapshot hashes and cover witnesses. Checked runner Python syntax, configuration construction, input guards, retained proof/witness copying, failure handling and ZIP packaging with deliberately failing local tool stubs. No EDA proof was executed in this workspace. Upload the resulting ZIP after the WSL run, including an unresolved result.
