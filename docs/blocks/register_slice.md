# Register slice reuse contract

## Configuration
DATA_WIDTH is an unsigned elaboration-time parameter, default 32.
DATA_WIDTH must be at least 1; zero is unsupported and prohibited.
The RTL does not currently enforce this restriction automatically.
Widths tested: 1, 3, 8, 16, 32, 33, 64, 65, 128.
There is no power-of-two requirement.

## Clock and reset
All interfaces belong to clk; this block performs no clock-domain crossing.
rst_n is synchronous, active low, and must meet clk timing requirements.
At a rising edge with rst_n low, the stored transaction is discarded.
Only validity is reset; payload data is not reset.
Transfers are counted only on edges with rst_n high.
Ready and valid outputs are not combinationally masked by reset.
Connected producers/consumers must use the same reset-cycle accounting.

## Transfers and backpressure
Input acceptance: rst_n && s_valid && s_ready at a rising edge.
Output delivery: rst_n && m_valid && m_ready at a rising edge.
Minimum forward latency is one cycle; maximum throughput is one item/cycle.
An occupied stage can deliver and accept its replacement on the same edge.
A stalled output retains valid and payload until consumption or reset.
Payload is meaningful only while m_valid is asserted.
A compliant producer holds valid and payload while awaiting acceptance,
unless reset cancels the transaction.

## Composition
s_ready = !valid_q || m_ready creates a combinational backward ready path.
Forward data and valid are registered.
Review surrounding ready logic for combinational loops and timing depth.
Two chained instances provide two storage entries and two-cycle minimum
forward latency. Shared-clock/shared-reset chain regression passes at
widths 1, 3, 32, 33, 64, 65, 128 with seeds 101, 202, 303.
Different reset arrangements require separate integration verification.

## Verification scope
Nine-width strict Verilator lint and directed simulation pass.
Nine-width ABC PDR property proofs and five covers per width pass.
Single-instance random regression: 27 runs, 6005 cycles/run.
Two-instance chain regression: 21 runs, 6124 cycles/run.
Formal assumes an initial synchronous reset; subsequent inputs are free.
The formal reference closely follows RTL state-transition equations.
The random scoreboard checks transactions, occupancy and conservation.
Directed blocked-input changes are intentional robustness stimulus.

## Physical characterization
Controlled original/buffered comparisons use matched physical inputs.
Buffered W64 and W128 implementations complete routing, extracted STA,
implemented-netlist equivalence and the selected 30-case corner screen.
Independent physical signoff, complete power/well infrastructure,
power analysis and CTS characterization-warning review remain open.
