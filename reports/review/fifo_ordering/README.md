# Watched-transaction ordering proof

Target: unchanged fifo_async.sv, DATA_WIDTH=32, DEPTH=16, independent clocks.

This is a NEW formal harness, not an edited production module or a replacement for the passing local/occupancy proofs. It uses the same coordinated startup-reset/no-runtime-reset contract. It checks an arbitrarily selected accepted write, selected at any point in the trace. Captured data is compared at the matching accepted-read ordinal. Selection occurs once; completion is latched so later modulo counter wraps cannot trigger recapture or repeat checking against stale data.

Independent ghost counts use modulus 2*DEPTH. Occupancy is their modular difference, and no unsigned absolute read-count/write-count ordering comparison is used. Bounds and consistency with DUT pointers are asserted, not assumed. Unread capacity prevents the writer lapping a pending selected transaction. The checker does not require clocks to progress and makes no eventual-delivery claim. The cover checks that selection and consumption can actually occur.

The runner refuses an RTL hash different from the reviewed occupancy snapshot. It writes only new timestamped proof directories, snapshots, configs, hashes and logs. It runs an ABC PDR safety job followed by a Z3 selected-word cover, each with a 180-second timeout. A timeout is unresolved, not a proof failure or a PASS. Both jobs preserve the payload storage needed by the comparison. No memory-removal assertion is applied here.

Local validation: Python 3.6 grammar check and an abstract queue/tracker sanity check over 80 random traces at depths 4 and 16, with late selection and repeated modulo wraps. The abstract check does not compile or prove this SystemVerilog. Actual HDL elaboration and formal verification must run using the user's WSL tools.

Extract this ZIP into $FIFO_REVIEW_ROOT/reports/review. It creates fifo_ordering/. In Ubuntu/WSL run:

    cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
    python3 reports/review/fifo_ordering/run_ordering.py

If FIFO_REVIEW_ROOT is unset, the runner uses that project path. The runner prints a results archive on success or a completed unsuccessful SBY result. Return that archive for inspection, especially for a failed assertion or timeout. A tool startup exception can require inspecting the printed run directory directly.

PASS would establish the watcher's safety assertions under this digital model. It would not qualify analog metastability, receiver timing, Gray physical coherence or runtime reset.
