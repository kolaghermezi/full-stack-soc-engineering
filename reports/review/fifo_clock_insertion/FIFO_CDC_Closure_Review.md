# FIFO physical CDC review — 32 x 16 reusable block

## Disposition

The reported crossing and interstage checks pass for the existing routed candidate in all 15 surveyed cell/RC combinations. Structural review found no unintended first-stage functional fanout. No implementation change is justified by these reported checks.

This closes review of the supplied survey, not unconditional silicon CDC signoff. Root-referenced Gray-coherence acceptance still needs source-clock insertion evidence and explicit clock/aperture bounds. MTBF and receiver timing remain conditional integration requirements as requested. The production RTL, implementation and accepted constraints remain unchanged.

## Evidence reviewed

Source archive: `physical_cdc_results_20261210T032455973448Z.zip`.

- 15 successful OpenROAD processes, each with complete SPEF driver annotation.
- Exactly 150 crossing max records and 300 interstage records; all 450 report MET.
- Each case contains the intended ten chain indices, one crossing max and interstage max/min per chain.
- No warning/error or truncated structural-cone markers in the 15 logs.
- `changed_inputs` is empty in the recorded before/after hash check. The two packaged executable source files match their recorded hashes.
- All 150 chain observations agree on register identities, cell types, stage-one fanout and reset connectivity across corners.

Prior digital formal evidence separately passed occupancy safety, ownership, payload retention and matching-read correctness at 32 x 16. The composed proof uses established lemmas, a coordinated-reset epoch, independent digital clocks, and no analog metastability model. A watched-read witness reached step 10. Prior fill/drain guided cover reached step 102; that coverage uses a constrained clock scenario rather than proving every clock ratio.

## Measured timing

All values are ns. Crossing values include source clock-to-Q, reset gating and routed data flight, measured from the source register clock pin. They exclude source clock-tree insertion because the accepted crossing exception uses `-ignore_clock_latency`.

| Crossing direction | Source nominal period | Largest source-CLK to first-D arrival | Minimum reported crossing setup slack | Minimum interstage setup slack | Minimum interstage hold slack |
|---|---:|---:|---:|---:|---:|
| wr Gray to rd synchronizer | 10 | 1.125657 | 8.525142 | 12.600206 | 0.277131 |
| rd Gray to wr synchronizer | 14 | 1.140543 | 12.507388 | 8.604547 | 0.271955 |

Largest arrivals and worst setup margins occur at SS -40 C / 1.60 V with max RC. Worst interstage hold margins occur at FF -40 C / 1.95 V with min RC. These are ordinary setup/hold results under the current model, not metastability settling-time characterization.

Using only the clock-pin data flight and nominal source periods leaves 8.874343 ns (wr to rd) and 12.859457 ns (rd to wr). These differences are NOT final coherence margins: root clock insertion, minimum update period, aperture, distribution variation and a justified next-update lower bound must be included in the actual comparison.

## Structural review

All ten source/first/second triplets use `sky130_fd_sc_hd__dfxtp_2` registers. Every first-stage Q drives exactly one input of one `sky130_fd_sc_hd__and2_2`. That gate output drives only the designated second-stage D. Its other input is the correct destination-domain reset: `rd_rst_n` for wr-to-rd, `wr_rst_n` for rd-to-wr. No additional functional consumer of first-stage Q was observed.

The reset gate is a real interstage logic element. The two stages must not be treated as an unqualified bare two-flop synchronizer for automated CDC recognition or metastability characterization. Both resets are synchronous, active low, and stable/deasserted during the operating epoch. Interstage timing does include the gate in the current reset-unconstrained timing model.

First-to-second instance-origin Manhattan distances range from 3.18 to 11.04 um. These are placement diagnostics, not pin-to-pin routed length or an MTBF acceptance threshold.

## Clock insertion measurement gap

Every log explicitly reports `CLOCK_LATENCY_UNAVAILABLE: command not installed`. The survey correctly completed its other measurements, but no clock-latency extrema were produced by that command. Do not reinterpret clock-pin-relative crossing values as root-relative values.

The accompanying focused follow-up requests rising-clock paths directly at the 30 actual source/first/second clock pins, for both min and max timing, across the same 15 cases. It uses the existing reporting-only STA setup and does not change exceptions. Raw reports must be checked for actual path presence and references before using their extrema.

For a sufficient root-referenced absolute-flight test, form a conservative maximum M from source-clock insertion plus clock-pin-to-first-D flight, then require:

`M + Gcoherence < Tsource_min + m_floor`

Here m_floor is a justified lower bound on the next update's root-to-D flight; Gcoherence includes the qualified aperture and residual variation/uncertainty. This conservative criterion is not an exact bus-skew measurement. Cross-clock hold exceptions were retained, so crossing minimum data flight was not measured in this survey.

## Receiver/reset guarantees to ship with the block

The integration contract in the original reporting package remains applicable:

- Transfers occur only on the relevant rising valid/ready handshake.
- During startup or destructive coordinated flush, hold both synchronous resets low, keep `in_valid=0` and `out_ready=0`, and run both clocks until each has sampled reset. Ignore uninitialized memory contents.
- Release reset with setup/hold satisfied locally; use qualified external distribution/release if the system reset is asynchronous.
- No independent live reset inside an operating epoch. Continuing clock/receiver progress is required for eventual delivery.
- Receiver capacitance, input transition limits, capture-clock displacement, setup/hold, interconnect flight and uncertainty must be supplied or constrained by the integrator.

Prior extracted payload bounds for the existing loading/model, rounded outward, are Dwr=4.93 ns, Daddr=6.31 ns and daddr_min=0.67 ns. With nominal read period 14 ns, the contract requires:

`4.93 + Bsetup + Eearly + J3 <= 42 ns`

`6.31 + Bsetup + J1 <= 14 ns`

`Lcap_max + Hreceiver + Uhold - dflight_min <= 0.67 ns`

Bsetup includes external maximum data flight, receiver setup and residual uncertainty minus capture-clock displacement. Eearly bounds early observation in root references. J3/J1 account for shortened read intervals; do not subtract these again if using guaranteed minimum interval sums. A different external load requires new timing evaluation. The existing positive 2 ns minimum output delay does not establish 2 ns receiver hold.

## Reliability disposition

The supplied Liberty text inventories contain no matched metastability/MTBF/tau terms. That search is not proof that no characterization exists elsewhere; ordinary Liberty timing tables do not supply a qualified analog failure-rate model.

No numerical MTBF/FIT acceptance is claimed. Required inputs remain the reliability target, qualified cell/PVT characterization, transition-rate assumptions, sampling aperture, and a resolution model accounting for the interstage reset gate. Published constants from an FPGA or another process must not be substituted for the actual SKY130 cells.

## Delivery status

The block has substantial completed digital formal, equivalence and extracted timing evidence. Deliver it with the conditional integration contract and evidence archive. Mark physical Gray coherence as awaiting the focused clock insertion measurement plus integration bounds, and mark numerical MTBF and receiver-specific acceptance as external integration obligations. Do not mark unrestricted physical CDC or tapeout signoff complete.
