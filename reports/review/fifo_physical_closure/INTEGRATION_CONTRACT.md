# Reusable 32 x 16 asynchronous FIFO: integration and physical CDC contract

This contract applies to the current flip-flop-memory `fifo_async` implementation, not an SRAM macro controller. It accompanies read-only measurements; it does not modify RTL, SDC, cell protection, routing or timing exceptions. It is not a Phase0 workbook.

## Evidence and scope

The existing 1516-instance routed candidate passed equivalence and router DRC, and the 15 reported cell/RC combinations passed the selected timing/electrical checks with complete parasitic annotation. The 32 x 16 formal proof chain establishes occupancy safety, watched-transaction ownership, stored payload preservation, and matching accepted-read correctness with independent digital clocks under the reset epoch below. Watched-read cover reached step 10. These are digital safety results, not analog metastability or unconditional eventual-delivery proofs.

Original RTL SHA256: `86b1f47ec02c98be816bdd6f9fd5535154984feeb1b669d302c58f9d27fd3a99`.

## Required functional and reset guarantees

1. Capture input on rising `wr_clk` only when `in_valid && in_ready`; capture output on rising `rd_clk` only when `out_valid && out_ready`. Data outside accepted transfers is not a valid transaction. The consumer must not capture on an asynchronous change of `out_valid`.
2. Both resets are synchronous and active low. Hold both asserted until each domain has sampled reset on at least one rising local edge. Provide running clocks for that initialization.
3. Keep `in_valid=0` and `out_ready=0` throughout initialization, and ignore output payload during reset. Storage is not cleared; the memory write condition is not independently reset-gated.
4. Release resets with setup/hold timing satisfied at their receiving synchronous logic in each domain. An asynchronous board/system reset needs a qualified external reset distribution/release scheme; a raw asynchronous release is not covered.
5. After initialization, keep both resets deasserted throughout the operating epoch. A restart is a coordinated destructive flush: quiesce both interfaces, discard outstanding contents, and repeat initialization for both domains. Independent live reset is outside the proof contract.
6. For eventual delivery, supply continuing read-clock progress and eventual receiver readiness. Safety proofs impose no fixed clock ratio and do not establish those fairness conditions.
7. The physical implementation must deliver coherent, non-future Gray-pointer history. Digital RTL proof does not model analog resolution failures. Reset must remain stable during normal interstage propagation; reset logic exists between synchronizer stages in the present implementation.

## Physical CDC survey and acceptance rules

The runner sources the accepted PVT STA script unchanged. It emits 10 crossing max paths and 20 interstage setup/hold paths per corner, full launch/capture clock trees, register types and locations, stage-one fanout, and the actual second-stage input cone. It inventories cell-Liberty reliability terms but does not infer characterized metastability constants from ordinary timing tables.

Review the two 5-bit Gray directions separately. Confirm each source Gray register reaches its designated first stage, the first stage has only the intended synchronizer data consumer, and there is no functional first-stage fanout or unexpected reconvergence. Classify the reset AND logic explicitly; bare two-flop synchronizer recognition is not sufficient for this topology.

The existing `-ignore_clock_latency` crossing exception suppresses launch insertion in crossing reports. The CSV therefore labels CROSS values as `source_clock_pin` and reports `clock_pin_to_endpoint_ns` (clock-to-Q plus data flight); it leaves CROSS `root_to_endpoint_ns` blank. Interstage root-referenced values retain propagated clock timing. The separate clock-latency survey, where supported by this installed tool, supplies network insertion extrema. For a conservative crossing root bound, add the maximum source-clock insertion to the maximum clock-pin-to-first-D flight; a maximum over all source-domain clock sinks is conservative. Missing clock-latency evidence remains an open measurement requirement. Existing cross-clock hold exceptions remain active, so this survey does NOT measure crossing minimum flight, exact bus skew, or negative/minimum clock insertion. `max(max_bit_delays)-min(max_bit_delays)` must not be called a worst-case bus-skew bound.

A conservative sufficient coherence test is:

`M + Gcoherence < Tsource_min + m_floor`

where M is the maximum source-root-to-first-stage-D arrival across bits and qualified corners, m_floor is a justified lower bound on that same reference-to-D flight for the next update, and Gcoherence covers sampling aperture, unmodeled variation and relative clock/distribution uncertainty. Using m_floor=0 is possible only when a nonnegative lower bound has been justified in the chosen root references. Nominal source periods are 10 ns for wr-to-rd Gray and 14 ns for rd-to-wr Gray; guaranteed minimum periods remain integration inputs. This is a conservative absolute-flight test, not an exact skew measurement or MTBF calculation. A failed conservative test requires a tighter min/max analysis before deciding an implementation change is necessary.

Interstage setup and hold must pass in all qualified corners. Review actual logic, loading, clock skew and setup timing to construct a metastability resolution model. Ordinary nominal setup slack alone is not a validated settling time or a numerical MTBF guarantee.

## Metastability reliability requirements

Obtain characterized constants for the actual SKY130 synchronizer cells at the required voltage/temperature and loading, and a model applicable to the interstage reset logic. Ordinary Liberty setup/hold and clock-to-Q numbers do not establish those constants.

For a qualified model of the form `MTBF_i = exp(Tresolve_i/tau_i)/(C_i * fclk_i * fdata_i)`, use the characterization provider's definitions and units for C, tau and Tresolve. Do not mix constants from another technology or FPGA. Model per-bit transition rates and aggregate relevant failure rates: `lambda_total = sum(1/MTBF_i)`. Translate to FIT only with consistent units: `FIT = lambda_per_second * 3600 * 1e9`. Independence is not required for a conservative union-bound sum, but common-mode reset/clock failures need separate treatment.

The integrator must supply an allowed failure rate or MTBF, clock frequencies, bounded pointer update rates, mission/PVT envelope, aperture assumptions and qualified characterization. No numerical reliability acceptance is claimed while these are unset.

## Receiver setup and hold envelope

Prior extracted measurements, rounded outward by 0.01 ns, give provisional bounds for the existing load/model:

- Dwr = 4.93 ns: write-clock-root to output settling.
- Daddr = 6.31 ns: read-clock-root/address change to output settling.
- daddr_min = 0.67 ns: earliest address-driven output change from the read root.

These are bounds on the reported model, not universal silicon extrema. The existing output load, input slew, uncertainty and RC/PVT assumptions must be accepted or re-evaluated for a real integration. A new external load requires timing re-analysis before these numbers can be reused.

With coherent publication and ownership, the earliest accepted capture is three read intervals after the first read edge observing a frontier that includes the word. Address-driven output selection has only one interval. Define:

- Bsetup = maximum output-to-receiver data flight + receiver setup + remaining setup uncertainty - receiver capture-clock displacement from the read root.
- Eearly >= 0 bounds how much earlier the observing read-root edge can be than the memory-write root edge. A conservative construction uses maximum observing-stage clock insertion minus minimum source-Gray clock insertion plus the qualified aperture allowance, clipped at zero.
- J3/J1 are reductions from three/one nominal read periods. If guaranteed minimum actual periods are used instead, do not subtract the same variation twice.

At nominal Trd=14 ns require both:

`4.93 + Bsetup + Eearly + J3 <= 42 ns`

`6.31 + Bsetup + J1 <= 14 ns`

For receiver hold, with Lcap_max the latest receiver-clock displacement, Hreceiver its hold requirement, Uhold remaining hold uncertainty, and dflight_min minimum external data flight:

`Lcap_max + Hreceiver + Uhold - dflight_min <= 0.67 ns`

This hold condition must be used together with unread-word ownership and coordinated reset. The positive 2 ns minimum output delay in the existing SDC is not evidence of 2 ns post-edge receiver hold. The present 2 ns external setup model is provisional, not an integrator-supplied receiver specification.

## Explicit integration inputs

`integration_requirements.json` lists unset receiver, clock, loading and reliability values. Null means not specified, never zero. The block can be delivered with conditional guarantees, but numerical physical CDC/MTBF and receiver timing acceptance must stay open until those inputs and matching characterization are supplied.

## Sources for reporting/model interpretation

- OpenSTA command reference: https://opensta.readthedocs.io/en/latest/Commands/
- OpenSTA implementation (report options are version dependent): https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/search/Search.tcl
- Intel/Altera metastability analysis overview (general concepts only, not SKY130 characterization): https://docs.altera.com/r/docs/683082/25.1/quartus-prime-pro-edition-user-guide/metastability-analysis-in-the-quartus-prime-software?contentId=3CBUkHSAI_WP06VDKqCqNQ
