# FIFO ordering proof v2

This is a new formal-only instrumented model of the reviewed 32x16 FIFO. It does not overwrite production RTL, original harnesses, implementation artifacts or timing constraints. The runner pins the original RTL hash, snapshots it, and inserts monitor.sv before the single endmodule in a copied source. A new FIFO_ORDERING_MONITOR macro enables that monitor for these jobs only.

Changes from the timed-out watcher:
- Track a chosen word with the actual write pointer at its accepted write. Choice remains arbitrary in time and occurs once; the data latch cannot be recaptured after wrap.
- Use the independently proven pointer increment/hold properties as part of the overall ordering argument rather than duplicating two ghost pointer counters in this job.
- Assert that the pending tag is inside the unread interval using explicitly sized modular differences.
- Assert that the selected memory slot retains the captured data while pending, and that an accepted write cannot overwrite that slot.
- Assert the original payload equality at the tagged accepted read.

All added relations are ASSERTIONS, not assumptions. The six startup/reset environment assumptions match the previous watcher: no traffic until both synchronous resets are sampled, followed by no runtime reset. Clocks are independent and may stall. The proof is safety only, not eventual delivery or MTBF. The selected-word cover checks a reachable consume event. Payload memory is retained because these properties need it.

The previous archive's AIGER map lists 8 assertion outputs. Outputs 4,5,6 proved (handshake equivalence and the two ghost/DUT pointer equalities); outputs 0,1,2,3,7 were unresolved (capacity, nonempty, payload equality, occupancy bound and pending-tag non-lap). The overall result remains TIMEOUT, not partial signoff.

Local checks cover Python 3.6 grammar, exact restoration of the RTL after removing the injected monitor, macro placement, and abstract pending-window/storage-retention checks. No local HDL compiler or formal engine is available; actual elaboration and proof results must come from WSL. This package is a revised proof attempt, not a passing result.

Extract this ZIP into reports/review to create fifo_ordering_v2/. In Ubuntu/WSL:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 reports/review/fifo_ordering_v2/run.py

The runner creates new proof directories and prints a results ZIP after success or an unsuccessful completed SBY run. Return that ZIP for review. Do not replace a TIMEOUT with PASS. Current physical timing qualification and runtime-reset work remain separate.
