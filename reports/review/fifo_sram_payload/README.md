# SRAM FIFO watched-bit payload proof

Run from WSL with Yosys, SBY and Z3:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 -m zipfile -e reports/review/FIFO_SRAM_Payload.zip reports/review
    python3 reports/review/fifo_sram_payload/run.py

Keep reports/formal/fifo_sram_review/control_bitvector_u3m8d_uo intact. It contains the completed control proof chain. Candidate RTL must remain under reports/review/fifo_sram_v1/rtl. FIFO_REVIEW_ROOT defaults to the current directory. FIFO_PDK defaults to the same pinned sky130A installation under the user's .ciel directory used in prior runs; set it explicitly if needed.

## Verified control milestone

The uploaded archive confirms unbounded digital control safety at logical depths 4, 16 and 256, each with 46 assertions. Both basecase and induction passed at every depth. The depth-256 bitvector induction completed at about 2 minutes 13 seconds. Source fingerprints match the simulated and structurally synthesized candidate. No candidate inputs or proof sources changed.

Guided full/fill/drain covers at depths 4 and 16 reached steps 62 and 222. Their witnesses contain four and sixteen writes respectively, followed by the same number of consumes, FULL observed, and final zero occupancy with no valid output. These are scenario witnesses, not unrestricted liveness proofs. No depth-256 full/drain cover has been run.

This milestone closes the stated digital control safety obligations under the recorded coordinated-reset and ideal pointer-sampling model. It does not close payload correctness, analog CDC, MTBF or macro timing.

## New property and projection

The payload proof chooses one arbitrary constant logical SRAM address and one arbitrary constant bit index 0..31. An unconstrained selector can watch any accepted write to that address, including a later ring-buffer reuse. It records the accepted bit and the full reservation-pointer tag. On consumption of that transaction, the delivered bit must match. Additional assertions check its queue rank, continued slot ownership, write capture, falling-edge commit, read request, returned bit and output register.

The address/bit choices are symbolic proof variables, not sampled test cases. Each data bit is written independently with all byte masks enabled and is copied without cross-bit arithmetic by the controller. Other output bits and reads of other addresses are unconstrained. Thus the model checks an arbitrary bit/location without expanding the entire 32x256 memory, while overapproximating data irrelevant to that watched property.

A watched-write witness is required in cover mode. The existing full/drain cover is retained as a second cover statement. There is no clock-fairness or eventual-consumption guarantee: safety checks correct delivery when the transaction is consumed, and rank/ownership invariants prevent it being silently skipped while watched.

## Memory contract

The selected sky130_sram_1kbyte_1rw1r_32x256_8 model captures requests on rising edges, commits writes on falling clk0 edges and returns read data after falling clk1 edges. The functional projection captures write/read requests, tracks the symbolic bit on a falling write edge and returns it on a falling read edge. The exact read controller samples it at the next rising edge. The initial tracked memory bit is unconstrained, matching storage that is not reset.

The formal return register retains the bit between enabled read edges. The supplied simulation model invalidates dout1 after its T_HOLD delay on rising edges and applies its DELAY after falling reads. Those analog/event delays are not modeled here. Correct physical operation still requires macro read access plus routing and setup to fit the falling-to-rising capture window, with adequate hold and pulse widths. The functional proof cannot establish those margins.

The runner pins and archives the selected behavioral macro model, SHA256 88eaee9f0c480065545479143bfef1e3186a5d97e4a7f79b8c57ad57637cdfeb, for review. The projection is hand-derived from its digital edge behavior; this package does not claim a formal equivalence proof against that simulation model or transistor implementation. Collision timing and analog behavior remain outside its scope.

## Non-circular dependencies

Before execution the runner verifies status/log/source hashes for all three completed control proofs and checks that both basecase and induction succeeded. It copies those records into the new archive. Only the 46 already proved control assertions are converted into assumptions in isolated proof copies, before appending the new payload assertions. The original environment contributes four additional assumptions; guided cover mode adds four scenario assumptions. New payload properties are never assumed.

This composition is sound for the digital control model because that proof permitted arbitrary read data at every formal step. Restricting those outputs to the projected memory behavior creates a subset of the already verified behaviors. The read controller logic and the control/reset/clock contract are unchanged. There are no circular dependencies on the new payload properties.

The production FIFO RTL, old flop FIFO, timing constraints and physical implementation are not edited. Added model-observation ports and monitors exist only in proof copies.

## Jobs and result review

The runner executes prove/cover at depth 4, then prove/cover at depth 16, then prove at depth 256. Safety uses smtbmc --syn --stbv z3, induction depth 12. Cover uses smtbmc --unroll z3, depth 320. Each job has a 180-second limit. A failure or unresolved proof stops subsequent jobs and still creates an archive. Upload that ZIP, including an unresolved result.

A future PASS remains conditional on review of model fidelity, dependencies, assertion/assumption counts and witnesses. Technology-mapped synthesis, equivalence, macro-aware STA, floorplan/routing/extraction and physical CDC closure remain subsequent work.

## Checks before delivery

Checked Python syntax, exact conversion of the previously proved control properties, preservation of all new payload assertions, reversal back to the original control logic, unchanged read-controller source, arbitrary-bit mask behavior, input provenance and runner failure/archive handling with deliberate local tool stubs. No HDL solver or simulation was available locally; this new payload proof has not yet been executed.
