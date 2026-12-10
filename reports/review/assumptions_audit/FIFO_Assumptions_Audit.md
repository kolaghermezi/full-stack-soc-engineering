# FIFO timing, CDC, and reset assumptions audit

Scope: reusable FIFO block; document external guarantees. No RTL, timing constraints, or accepted implementation files have been changed. This is an evidence-based static audit and a handoff for additional path reporting, not final CDC/MTBF signoff.

## Evidence and reproducibility

Input: `fifo_assumptions_20261210T001101408668Z.zip`. All 124 manifest entries matched their SHA-256 values. The implemented instance has DATA_WIDTH=32, DEPTH=16, five-bit pointers, 1,516 cells, and 552 flip-flops. A scalar gate/net graph parsed all 1,516 standard-cell instances. The relevant cells consist of ordinary combinational gates, buffers, and dfxtp flip-flops; clock roots were traced through clkbuf instances. DEF origin coordinates and the mapped netlist were checked independently of the STA script's name lists.

There are 13 final timing logs in this archive: 12 SS/FF cases and the TT maximum-RC case. Each contains 34 passing selected timing checks, complete driver annotation, and no reported slew/capacitance violations: 442 selected checks independently reviewed here. The TT minimum/nominal results reported in the conversation are not separately included in this input archive. This distinction does not invalidate those earlier results; it describes what can be independently checked from this archive.

The saved equivalence and routing outcomes are established in the conversation. This archive does not include their complete execution logs. The checks below do not reprove equivalence or perform independent layout DRC/LVS.

No Verilog simulator, Yosys, OpenROAD, or SymbiYosys executable was present in this analysis environment. RTL and formal jobs were not rerun. Supplied status files are historical evidence, not newly executed results.

## Findings

| ID | Finding | Status / significance |
|---|---|---|
| T1 | Active SDC uses 10 ns write and 14 ns read periods, with no explicit uncertainty or physical interface model. | Characterization assumptions, not a published integration timing envelope. |
| T2 | All I/O and reset delays are specified as 2.0 without separate min/max flags. | The same number supplies minimum and maximum delay assumptions. Hold results depend on this assumed earliest arrival/required time. |
| T3 | No `set_input_transition`, `set_driving_cell`, or `set_load` appears in the supplied active SDC or final STA script. | External input slew and output loading have not been qualified by these constraints. |
| C1 | Exactly ten cross-domain flop-to-flop D-cone dependencies were found: five write-Gray bits into read stage one, and five read-Gray bits into write stage one. | Matches all ten hard-coded chains in the active final STA script. No additional cross-domain flop-to-flop dependency was found by this structural trace. |
| C2 | Each first-stage Q has one direct load: a reset AND gate feeding its corresponding second-stage D. | No observed first-stage fanout into functional flag logic. The design does contain interstage combinational logic. |
| C3 | All ten interstage paths are in one destination domain per pair; nine pairs share a leaf clock net. | Positive structural evidence; one pair has different leaf nets, which is not inherently a defect. |
| C4 | DEF instance-origin Manhattan distances range from 3.18 to 11.04 microns. | Diagnostic placement measurements only; not pin distances, routed lengths, or an MTBF result. |
| C5 | `cdc_strategy.md:37` says no combinational logic between stages, while every mapped pair includes `and2_2`. | Documentation and implemented policy differ. The AND implements synchronous destination reset. Review/record the reset-gated structure and its settling-time impact; do not automatically classify it as broken CDC or silently remove reset logic. |
| C6 | Gray source-to-stage-one max delays are 10/14 ns with `-ignore_clock_latency`; hold exceptions apply only to those crossings. | The exceptions remain narrow. A quantitative pin-level Gray coherence/flight-time review and MTBF assessment are still missing. |
| C7 | Every out_data bit has combinational support from 16 write-domain memory flops and four read-domain pointer flops. | The payload path crosses the domain boundary under FIFO protocol control. The 34-report set does not establish its physical settling guarantee or classify all clock-pair paths. |
| R1 | Both resets are active-low synchronous resets. | Each needs a running local clock and setup/hold-compliant assertion and release. An asynchronous reset input cannot be assumed safe merely because it is named rst_n. |
| R2 | Memory write logic has no reset condition; `in_ready = !full`. | With reset sampled, full=0 and in_ready=1. An asserted in_valid can overwrite mem[0] while pointers remain zero. The reset diagnostic explicitly expects this behavior. |
| R3 | Tests require coordinated reset; independent reset invalidates FIFO contents. | Preserve this as the reusable-block contract. Independent live reset is unsupported unless a separate flush/reinitialization protocol is added and verified. |
| R4 | Representative data/occupancy/recovery harnesses require both resets sampled, no startup traffic, then permanently deasserted resets. | Those jobs do not establish runtime reset safety. They also do not model analog metastability. |
| F1 | 29 saved formal status files: 26 PASS, three UNKNOWN. | PASS includes cover and BMC results; UNKNOWN is not PASS. Status files alone do not tie a past run to the supplied current RTL hash. |
| F2 | Symbolic-data harness defaults to width 8, depth 4; its SBY job is BMC depth 20 with no parameter override. | Bounded compact-configuration evidence, not an unbounded proof of the implemented width-32/depth-16 FIFO. |

## Source evidence

- `rtl/common/fifo_async.sv:269-302`: ASYNC_REG intent on the four synchronizer vectors.
- `rtl/common/fifo_async.sv:413-435`: ready/valid and acceptance equations, with no reset qualification.
- `rtl/common/fifo_async.sv:451-455`: combinational memory read.
- `rtl/common/fifo_async.sv:530-582`: synchronous reset of both stages of each destination synchronizer.
- `rtl/common/fifo_async.sv:643-651`: unconditional-on-reset memory write when write_fire is true.
- `rtl/common/fifo_async.sv:671-743`: local synchronous pointer and flag resets.
- `constraints/fifo_async/fifo_async_pre_sta.sdc`: the 10/14 ns clocks and 2.0 I/O/reset delay assumptions.
- `scripts/fifo_async/review/pvt_ss_branched_sta.tcl:25-35`: the ten targeted max-delay/hold exceptions. The earlier `_0904_`-style mapped SDC is not sourced by this active script.
- `tb/directed/fifo_async/tb_fifo_async.sv:224-288`: coordinated reset and quiescence; both resets released on a read-clock falling edge, not independently on each local clock's falling edge. Simulation scheduling here does not establish safe hardware reset delivery.
- `tb/review/fifo_async/tb_fifo_async_reset.sv:173-243`: coordinated and staggered release with traffic withheld.
- `tb/review/fifo_async/tb_fifo_async_reset.sv:254-288`: expected reset-time memory write diagnostic.
- `formal/fifo_async/fifo_async_cdc_symbolic_data_formal.sv:137-203`: sampled-reset initialization and assumptions prohibiting later resets.
- `formal/fifo_async/fifo_async_cdc_symbolic_data_bmc.sby`: mode bmc, depth 20, multiclock on.

`structural_findings.json` contains all ten crossing mappings, direct stage-one fanouts, reset-gate support, and per-pair placement measurements. The structural inspection is a scalar netlist support analysis; it does not model analog behavior, pin timing arcs, external capture registers, or physical shorts/opens.

## External contract for the existing RTL

These obligations describe how to use the existing block safely; they are not new RTL features.

1. **Separate clock domains.** Treat the two clocks as unrelated regardless of the illustrative 10/14 ns numbers. Integrators must provide their minimum periods, jitter/uncertainty, clock delivery assumptions, and operating PVT range. Re-evaluate Gray timing budgets if rates or the implementation change. Do not add blanket exceptions that disable the existing Gray constraints or synchronous interstage paths.
2. **Local synchronous interfaces.** Present in_valid/in_data relative to wr_clk and out_ready relative to rd_clk. A transfer occurs only at the corresponding rising edge when valid and ready are both asserted. The producer must hold a pending valid/data transaction until acceptance. The consumer must only sample payload on a valid read handshake.
3. **Explicit physical I/O budgets.** Supply distinct earliest/latest arrivals and output requirements, input transition or driving-cell models, and receiving loads. The existing 2.0 numbers are placeholders and must not be advertised as measured board/SoC budgets. Do not replace missing minimum delays with arbitrary zeros.
4. **Coordinated destructive reset epoch.** Quiesce both sides before a startup or runtime reset: in_valid=0 and out_ready=0. Assert both resets and keep both clocks running until each domain has sampled reset low on at least one valid rising edge; multiple cycles are a practical implementation margin, not an RTL-specified minimum. Clear any external queue scoreboard/epoch, discarding pre-reset contents. One-sided live reset and preservation of queued data across reset are outside the contract.
5. **Local reset timing.** Both assertion and release must meet the local synchronous reset setup/hold requirements. If the reset request originates asynchronously, an integrator must provide a suitable local reset-generation/release scheme. No such generator is present in this module. Arbitrarily short reset pulses or reset with a stopped local clock do not guarantee initialization.
6. **Release and restart.** Traffic remains quiescent throughout reset and while the integration controller establishes that both sides have completed reset and local release. Staggered release is permitted by the reviewed tests only with this quiescence. Do not use in_ready alone as reset-completion evidence, since it can already be high during reset. No fixed universal restart-cycle count is certified by this audit.
7. **Payload visibility.** Memory is not cleared. out_data may show old or unknown values while out_valid=0. Do not interpret those values as queue contents. The integrator must respect valid/ready and the qualified payload settling requirement.
8. **Clock stoppage.** A stopped clock prevents local reset sampling and synchronization progress. Bounded full/empty recovery requires appropriate clock progress. These artifacts do not establish a clock-gating or stopped-clock restart protocol.
9. **Metastability qualification.** ASYNC_REG, proximity, and digital STA are supporting evidence, not a numerical failure-rate guarantee. A published MTBF claim needs cell characterization, actual clock/event rates, interstage timing (including reset gates and skew), and an acceptance target. These values are not supplied here.

## Gray and synchronizer acceptance work

The RTL generates and registers Gray pointers; source increment transitions change one bit in normal operation. A receiving domain can skip source states, so do not assert one-hot changes between arbitrary successive synchronized samples. Reset is also a separate epoch and can change multiple pointer bits.

The current cell-based path reports include clock-to-Q, reset gating and setup terms. Their positive slack does not itself report the maximum-minus-minimum arrival spread over a Gray bus. Define the source-rate and reset assumptions, then check actual pin-level path bounds and the applicable skew envelope across all five bits and required corners. Preserve interstage setup/hold checks. Resolve the documentation's bare two-flop policy versus the reset-gated mapping explicitly.

## Payload acceptance work

The written word and the published write pointer are related by the same write event, but the payload does not traverse two destination data registers. Safety relies on pointer synchronization, local flag sequencing, address stability, queue ownership, and payload settling before an accepted read. Derive the earliest eligible read/capture relative to the write and compare it with worst-case payload propagation plus the external capture requirement. The asynchronous read mux must also satisfy read-address-to-output timing and stable output during backpressure.

Ordinary wr_clk-to-rd_clk payload reports may impose an artificial phase relation for unrelated clocks. A violation in such a diagnostic is a classification task, not automatically a FIFO logic bug. Conversely, blanket-false-pathing payload paths without a physical/protocol bound is not closure.

## Formal evidence to retain and extend

Unknown saved jobs: `fifo_async_cdc_rd2wr_prove`, `fifo_async_wr`, and `fifo_async_wr_transition`. A separate `fifo_async_wr_transition_pdr` status is PASS; this does not change the original UNKNOWN status. Treat proof, bounded safety, and existential cover as separate evidence categories.

For this reusable-block contract, the useful next verification addition is a coordinated destructive runtime-reset scenario: nonempty FIFO, traffic quiesced before reset, both resets sampled with varying clock phases/release order, old queue discarded, then distinguishable new payload delivered exactly once. Keep the reset-time write diagnostic as a contract test. Do not silently change ready/valid reset behavior because doing so changes the characterized/equivalent implementation.

Re-run selected proof/test configurations against the current source with recorded hashes and parameter values before claiming current proof provenance. Do not model metastability as an RTL logic proof result.

## Immediate next step

Run the bundled `run_assumptions_audit.py` inside the existing OpenLane container. It verifies five source/implementation fingerprints, loads the final ODB and matching SPEF, and runs additional reports at SS -40C/max RC and FF -40C/min RC. It does not edit RTL/SDC or write a design database. The existing baseline STA script creates new case directories and the runner saves fresh timestamped logs.

The supplemental reports cover global worst paths, both cross-clock directions, reset inputs, input/output interface min/max paths, write-memory-to-output paths, and constraint coverage. They deliberately retain the characterization constraints so missing budgets are not replaced with guessed values. Unsupported bus-skew/report commands are probed with help only. Capability warnings are separated from the earlier reporting diagnostics.

These are selected path reports, not exhaustive path enumeration. In particular, the `-unconstrained` flag includes unconstrained paths in addition to constrained paths; it is not an unconstrained-only filter. The runner's violation-row count is not a signoff verdict and may include the same physical path in several report sections.

After the results return, classify payload timing and any uncovered paths; then finalize the reusable-block contract and version any accepted constraints/documentation updates. Keep the accepted characterization checkpoint intact.

## References

- OpenSTA SDC command implementation and input-delay semantics: https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/sdc/Sdc.tcl
- OpenSTA report_checks behavior, default per-group reporting, and unconstrained inclusion: https://github.com/The-OpenROAD-Project/OpenSTA/blob/master/search/Search.tcl
- Intel/Altera synchronization-chain discussion (interstage logic and settling-time/MTBF considerations): https://docs.altera.com/r/docs/683323/18.1/quartus-prime-standard-edition-user-guide-design-recommendations/synchronization-register-chains?contentId=4ik~vgG_parEnbIrlosnbQ
- Clifford E. Cummings, Simulation and Synthesis Techniques for Asynchronous FIFO Design, SNUG 2002 (reference architecture; its reset implementation is not identical to this module): https://ftp.sigmet.vaisala.com/files/custom/vaisala/ProgrammingDocs/Verilog/CummingsSNUG2002SJ_FIFO1.pdf
