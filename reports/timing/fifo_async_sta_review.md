# Section 13 — FIFO Timing Characterization

## Clock constraints

wr_clk: 10.000 ns (illustrative target)
rd_clk: 14.000 ns (illustrative target)

## Technology

Process: Sky130
Library: To be identified
Corner: Typical (initial characterization)

## Synthesis baseline

DATA_WIDTH: 32
DEPTH: 16
Generic cell count: 1134
Sequential bits: 552
Memory: 512 enabled flip-flops
Structural check: PASS

## Pre-layout timing results

Worst setup path: Pending
Worst setup slack: Pending
Worst hold path: Pending
Worst hold slack: Pending
Unconstrained endpoints: Pending
Estimated Fmax, write domain: Pending
Estimated Fmax, read domain: Pending

## CDC timing

Gray-pointer crossings: Strategy documented
Synchronizer stage1-to-stage2 timing: Pending
Mapped CDC delay exceptions: Pending

## Limitations

No placement or routing.
No extracted wire parasitics.
Clock network not physically implemented.
No physical CDC signoff.

## Sky130 pre-layout characterization results

Tool: OpenSTA 2.4.0
Library: sky130_fd_sc_hd__tt_025C_1v80
Mapped standard cells: 819
Sequential state: 552 bits

Clock assumptions:
- wr_clk: 10.000 ns
- rd_clk: 14.000 ns

Internal register-to-register timing:
- Write worst setup slack: +6.57 ns
- Read worst setup slack: +7.21 ns
- Write worst hold slack: +0.41 ns
- Read worst hold slack: +0.41 ns

Provisional interface timing:
- Write-domain worst setup slack: +4.92 ns
- Read-domain worst setup slack: +5.54 ns
- Write input-to-register slack: +4.92 ns
- Read input-to-register slack: +10.68 ns
- Write register-to-output slack: +7.62 ns
- Read register-to-output slack: +5.54 ns

Mapped CDC results:
- Write-to-read: 5 of 5 paths reported
- Worst write-to-read max-delay slack: +9.45 ns
- Read-to-write: 5 of 5 paths reported
- Worst read-to-write max-delay slack: +13.44 ns
- No warnings from corrected CDC constraint run

Synchronizer timing, sampled bit:
- Read-domain sync1-to-sync2 setup: +13.49 ns
- Read-domain sync1-to-sync2 hold: +0.41 ns
- Write-domain sync1-to-sync2 setup: +9.50 ns
- Write-domain sync1-to-sync2 hold: +0.41 ns

Limitations:
- All timing is pre-layout.
- Ideal clocks; no physical clock skew.
- No extracted interconnect parasitics.
- Input/output delays are illustrative assumptions.
- Reset timing assumes domain-appropriate synchronous control.
- Bus skew has not been physically verified.
- Metastability MTBF has not been characterized.
- Multi-corner signoff has not been performed.
- Sync1-to-sync2 results above sample one bit per direction.
- CDC constraint instance names must be revalidated after resynthesis.

Conclusion:
Pre-layout timing feasibility demonstrated at the
illustrative write/read clock targets.

Not a physical timing signoff.
