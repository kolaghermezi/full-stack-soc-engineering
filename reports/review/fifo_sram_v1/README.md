# SRAM-backed async FIFO candidate v1

## Status and scope

New source and self-checking testbench prepared from the uploaded PDK models. No local HDL compiler/simulator is available in the authoring workspace, so this package has NOT yet passed simulation, formal, synthesis or physical timing. Run the included Icarus regression and return its result archive. The qualified `rtl/common/fifo_async.sv` is neither edited nor replaced. Keep this candidate isolated until validation succeeds.

## Source organization

- rtl/fifo_async_sram.sv: asynchronous pointer/credit control, delayed write publication and top-level integration.
- rtl/fifo_sram_storage.sv: exact installed `sky130_sram_1kbyte_1rw1r_32x256_8` instance; port 0 writes, port 1 reads.
- rtl/fifo_sram_read_ctrl.sv: one pending macro read and one held output register.
- tb/tb_fifo_async_sram.sv: accepted-transfer scoreboard, full-capacity fill, drain, random stalls/traffic, payload comparison, stalled-output stability and destructive restart.

Logical DATA_WIDTH is fixed at 32. Logical DEPTH is a power of two from 4 to 256, default 16. The physical macro is always 32x256; upper address bits are tied low for smaller logical depths. Depth16 uses only 16 of the 256 physical words. Source parameter guards prohibit other geometries; invalid-configuration tests and wider formal proof are still required. No extra logical capacity is claimed for the output register: its word retains SRAM ownership until the consumer accepts it.

## Critical model findings

The supplied macro registers address/control/data on each port's rising clock edge. Its behavioral model writes memory on falling clk0 and returns read data after falling clk1 plus DELAY. The matching Liberty has rising-edge input constraints and falling-edge dout1 timing. The model's DELAY=3 and T_HOLD=1 are explicitly arbitrary placeholders. They are used unchanged in regression and do not certify real access time or hold.

Publishing the just-accepted write frontier at the accepting rising edge would allow a sufficiently fast read domain to see data before the modeled write commits. This candidate separates the reservation pointer from the published Gray pointer: reserve on the accepted write, publish that reservation on the following write rising edge, after the intervening write falling edge. The clock must provide valid duty cycle, minimum pulses and write completion timing. A final accepted write needs another write rising edge to become visible remotely; stopping the write clock immediately after acceptance does not guarantee delivery.

The read controller issues a request in IDLE, captures the macro's result on the next read rising edge in WAIT_DATA, then presents a stable output in HOLD. The macro's falling-edge-to-next-rising-edge data path must meet the output register setup/hold requirements. Real Liberty STA must check that half-cycle path and pulse widths; a clock period check alone is insufficient. With continuous readiness, this conservative controller consumes at most one word every three read cycles. Prefetch/pipelining optimization is deferred until correctness is established.

Read credit is released only on out_valid && out_ready, not on request or fetch completion. `empty` means no deliverable output (`!out_valid`) and may be high while a memory fetch is pending; it is not an exact storage-occupancy flag. An internal storage_empty uses the synchronized published pointer. `out_valid = !storage_empty` would be wrong for this synchronous-memory interface.

The actual macro has active-low csb0/csb1 and active-low web0, with active-high four-byte wmask0. Full-word writes use wmask0=1111; port0 reads are disabled. The wrapper does not generate a new clock or use raw dout1 as a CDC synchronizer. USE_POWER_PINS exposes and forwards vccd1/vssd1; real power hookup/physical verification remains integration work.

## Reset contract

Hold both local active-low synchronous resets asserted with both clocks running until each has sampled reset. Keep in_valid=0 and out_ready=0 during initialization and coordinated flush; release reset with valid local timing. No independent live reset is supported. Contents and pending reads are discarded on a coordinated reset epoch. Memory is not cleared. The read state and output-valid indication reset; pre-reset output contents must not be consumed afterward. Tests use an external quiescence interval before destructive reset; system reset distribution and release require separate qualification.

## How to run

Extract this ZIP under the project's reports/review directory. Prefer Ubuntu/WSL with Icarus 12 already installed. The runner also works in a container if iverilog and vvp are installed there. It locates the same project and supplied PDK revision by environment variables or known home paths.

```
cd /home/mcjesus_abernathy/ca_soc_engineering/full-stack-soc
python3 -m zipfile -e reports/review/FIFO_SRAM_V1.zip reports/review
python3 reports/review/fifo_sram_v1/run.py
```

The nine jobs exercise DEPTH4/16/256 at write/read periods 10/14, 18/8 and 8/18 ns, with a 0.25 ns read-clock phase offset. Each has a deterministic fill/drain, 2500 random write cycles, a stalled-data destructive reset, and 400 post-reset random write cycles followed by drain. These model-time periods deliberately allow the arbitrary 3 ns behavioral read delay to finish; they are not physical operating-frequency recommendations. No coincident-edge or phase sweep, reset-event sweep, formal proof, or hardware timing signoff is claimed by this initial regression. The runner flags the macro's collision warning and any data/stability/capacity mismatch.

Inputs are fingerprinted; the original source and installed macro/Liberty must match the supplied snapshot. Production RTL/PDK inputs are hashed before and after the tests. New results go under reports/review/fifo_sram_v1_runs/<timestamp> with logs, source snapshots, hashes and a ZIP. Commands are recorded in each test log. Test totals reflect only runs that actually complete. Return fifo_sram_v1_results_<timestamp>.zip even if a test fails.

## Physical and proof follow-up

Only the selected macro's own TT 1.8 V / 25 C Liberty is provided. Do not combine its timing with the differently named `sram_1rw1r_32_256_8_sky130` variant, even when dimensions or port widths look similar. The selected LEF is 479.78 by 397.5 micrometers, larger than the previous FIFO's 300 by 300 micrometer die. It needs a new macro-aware floorplan, power/obstruction/halo treatment, clock integration and route/extraction flow; no old physical envelope or 50 fF output rating carries over.

After simulation, prove reservation/publication ownership across the half-cycle commit model, no overflow/underflow, stable output, no read/write address collisions under the macro's restrictions, and watched-transaction ordering at the selected logical depth. Establish simulation/formal model consistency rather than pretending the macro's behavioral code is synthesizable storage. Synthesis must retain exactly one matching SRAM black box, not infer another 8192 FF memory. Then check macro setup/hold, falling-edge read-to-output-register setup, write commitment/publication, clock pulse widths, Gray coherence, output loads, reset and analog reliability with supported timing/physical models.

This source package is a bring-up candidate, not a replacement for the qualified flop-based FIFO or an SRAM-controller signoff result.
