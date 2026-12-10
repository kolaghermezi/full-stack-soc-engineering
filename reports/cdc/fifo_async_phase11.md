# Phase 11 — Asynchronous FIFO CDC/RDC Review

## Clock domains

- wr_clk: write pointer, full flag, memory write,
  synchronized read-pointer observation.
- rd_clk: read pointer, empty flag,
  synchronized write-pointer observation.

## CDC crossings

1. rd_ptr_gray -> rd_ptr_gray_sync1 ->
   rd_ptr_gray_sync2 (wr_clk)
2. wr_ptr_gray -> wr_ptr_gray_sync1 ->
   wr_ptr_gray_sync2 (rd_clk)
3. FIFO payload storage: write-clock updates,
   combinational read datapath controlled by
   read-domain FIFO ownership protocol.

## Synchronization architecture

- Gray-coded source pointers.
- Two destination-clock flip-flop stages.
- Registered full/empty comparisons.
- Bounded formal synchronization and flag checks passed.
- Physical metastability behavior not formally modeled.

## Reset architecture

- wr_rst_n and rd_rst_n are active-low synchronous resets.
- Write-domain registers and synchronizer stages
  reset on wr_clk.
- Read-domain registers and synchronizer stages
  reset on rd_clk.
- Storage array is not reset.
- Handshakes are not directly gated by reset.
- Unilateral reset during traffic is unsupported.
- Coordinated reset and traffic quiescence required.

## Verified evidence

- Gray-pointer synchronization: bounded formal PASS.
- Gray transitions: bounded formal PASS.
- FIFO occupancy and data safety: bounded formal PASS
  at previously tested depths.
- Address wraparound: COVER PASS.
- Full pointer rollover: COVER PASS.
- Full and empty recovery: COVER PASS.
- Registered flag consistency: BMC PASS, depth 30.

## Open CDC/RDC risks

1. Reset sequencing and unilateral-reset behavior.
2. Physical Gray-bus delay/skew constraints.
3. Synchronizer preservation and placement.
4. Metastability MTBF calculation.
5. Dual-clock storage mapping and timing.
6. Physical CDC/RDC structural analysis.

## Closure status

RTL architecture reviewed.
CDC/RDC physical signoff not complete.
Reset-use contract proposed; not yet system-validated.
