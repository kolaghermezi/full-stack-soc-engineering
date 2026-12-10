# Receiver setup/hold, load and clock budget contract

## Disposition

The equations below finalize the reusable FIFO's receiver interface budget for the existing extracted model. They do not invent a receiver's setup/hold time, load, clock jitter or failure-rate target. The user selected explicit external integration requirements rather than assumed device values. A positive external-capacitance rating requires the accompanying loaded analysis; that rating is not yet established by the existing evidence.

The accepted SDC specifies 10 ns wr_clk, 14 ns rd_clk and positive 2 ns output delay, without explicit external output load or clock uncertainty. Extracted on-chip wire capacitance remains present. “No explicit external load” does not mean zero total electrical capacitance. The accepted files and routed implementation are preserved. The load sweep applies only additional port capacitance in separate, disposable STA processes; it writes reports, not modified SDC/ODB/netlists.

## Clock and receiver reference definitions

All data bounds below are referred to the appropriate FIFO clock root. Receiver capture is the rising read-clock valid/ready handshake; do not capture merely because out_valid changed after an edge.

- Fmax/Fmin: maximum/minimum external FIFO-output-to-receiver data flight, excluding delay already modeled by the characterized boundary load.
- S/H: receiver setup/hold at its actual data input over the intended operating envelope.
- Lmin/Lmax: earliest/latest receiver capture-clock displacement from the FIFO read-clock root. Positive means the receiver clock is later. Delay already covered by an explicit propagated receiver clock must not be charged twice.
- Us/Uh: remaining receiver setup/hold uncertainty, excluding contributions represented elsewhere.
- J1/J3: reductions in the nominal one-read-cycle or three-read-cycle interval. If guaranteed minimum interval sums are used instead, do not subtract the same variation again.
- E: possible early observation of write publication in clock-root references. The reviewed clock survey supports E <= max(0, A + Uobs - 0.241 ns) for the supplied same-corner model, with A the qualified aperture and Uobs additional relative insertion/variation. Those quantities remain external requirements. Do not set E=0 without justification.

Define Xsetup = Fmax + S - Lmin. The effective setup requirement is Xsetup + Us. Define Xhold = Lmax + H + Uh - Fmin.

External pin capacitance, its induced driver delay and external flight are different quantities. Model receiver pin capacitance once as part of the effective boundary load; include off-block interconnect flight once using an interconnect model consistent with that load. For a real distributed receiver network, extract it together with the block or use a qualified equivalent instead of double-counting a lumped load and the same RC delay.

## Final baseline payload envelope

For the currently reported external-load condition, use rounded-outward model bounds Dwr=4.93 ns, Daddr=6.31 ns and daddr_min=0.67 ns. The pads address printed precision, not unmodeled PVT/OCV, jitter or new loading.

| Check | Required inequality | Existing model limit |
|---|---|---:|
| Read-address setup, one cycle | Xsetup + Us + J1 <= 14 - Daddr | 7.69 ns |
| Newly written payload setup, protocol observation | Xsetup + Us + E + J3 <= 42 - Dwr | 37.07 ns |
| Read-address-driven hold | Xhold <= daddr_min | 0.67 ns |

Both setup inequalities and the hold inequality must hold for every bit. The three-cycle publication interval does not extend the read-mux/address path beyond one cycle. The publication argument requires the proven ownership/reset epoch plus coherent, non-future Gray publication and qualified synchronizer behavior.

Thus the admissible receiver setup is:

S <= min(7.69 - Us - J1, 37.07 - Us - E - J3) - Fmax + Lmin.

The admissible receiver hold is:

H <= 0.67 + Fmin - Lmax - Uh.

If either right-hand side is below the actual receiver requirement, that integration does not meet this contract; do not waive it based on a positive ordinary STA slack elsewhere.

If the existing provisional Xsetup=2 ns is retained as a reference profile, Us+J1 may consume at most 5.69 ns and Us+E+J3 at most 35.07 ns. These are ceilings on sums, not independently available allocations. An older, more conservative construction E=0.45+A gives Us+A+J3 <=34.62 ns; it remains sufficient. None of these comparisons establishes the receiver's actual setup or loading.

For hold at Lmax=0 and Fmin=0, H+Uh <=0.67 ns. A late receiver clock consumes this allowance; justified minimum external data flight increases it. Current positive 2 ns minimum output delay requires an ideal-root arrival at -2 ns: it is not a physical guarantee of 2 ns post-edge hold.

Unread-word ownership and delayed return of read credit are required alongside the address-driven hold check. An unrelated write-root-to-output minimum by itself cannot establish a receiver hold guarantee under arbitrary clock phase. Active reset is excluded from traffic timing.

## Applying clock uncertainty

Allocate each effect once in each timing inequality. If Us already includes a particular phase/jitter allowance, do not also include that allowance in J1 or Lmin. For hold, do not count the same capture variation in both Lmax and Uh. A one-cycle shortening bound cannot automatically be reused unchanged for three cycles; use a qualified bound on the actual three-cycle interval.

Receiver-only budgets are not permission to assign the full available margin as global FIFO clock uncertainty. Prior rounded register-launched domain reports have minimum setup slack 4.41 ns (write) and 5.70 ns (read), and minimum hold slack 0.27 ns (write) and 0.28 ns (read). Allowing 0.01 ns for report precision leaves provisional ceilings of 4.40/5.69 ns setup and 0.26/0.27 ns hold before other variation. A common global hold-uncertainty assignment would therefore be limited by at most 0.26 ns of the reported margin, not the payload-only 0.67 ns. These are remaining modeled margins, not recommended assignments or full input/reset timing signoff. Loading can change the limiting domain checks, which the sweep reports again.

Any actual global uncertainty/OCV constraint change needs timing evaluation of all relevant register, interface and reset paths. The survey leaves accepted clock uncertainties unchanged and reports available allowances rather than silently assigning arbitrary values.

## Output loading characterization

No nonzero external output-capacitance maximum is certified by the existing unloaded/provisional timing evidence. The sweep evaluates candidate pin-load points of 0, 5, 10, 20 and 50 fF on each of the 32 payload outputs and four status/handshake outputs. These are characterization points, not assumed integration requirements or a pre-approved rating. Per bit, 5 fF=0.005 pF and 50 fF=0.05 pF.

Each point uses all 15 existing cell/RC cases. At each case the tool reports 128 payload paths, eight status/control paths and four local-domain paths, then max-slew/max-capacitance violations. Unit verification requires the expected 1 pF Liberty capacitance unit. The uniform sweep exposes the existing internal fanout to the additional loads as well as the output driver delays.

For a chosen maximum-load candidate Cmax, compare its measured worst setup arrivals to the receiver setup inequalities. Use the bounding minimum-load condition Cmin for hold, not only the larger-load minimum arrival. The proposed default characterization interval starts at Cmin=0; actual coupling/effective capacitance and a distributed external network must be bounded appropriately. Inspect intermediate samples and electrical checks before accepting a continuous capacitance interval; a few grid points do not automatically qualify arbitrary networks or extrapolation.

For each reviewed load, replace the constants in the setup/hold equations with rounded-outward measured Dwr(C), Daddr(C) and daddr_min(C). Available setup allowances become 42-Dwr(C) and 14-Daddr(C); available address-driven hold allowance is daddr_min(Cmin). Added load cannot be credited as a universal hold fix.

Review out_valid, empty, full and in_ready separately. Their one-cycle setup and hold bounds come from their own reported arrivals, not the payload constants. Physical valid/ready capture requires the control outputs and payload to satisfy their respective receiver timing. Preserve the selected local timing/electrical checks as well; do not accept a load solely because payload setup passes.

## Required acceptance record

Record the receiver cell/device and PVT range; Fmax/Fmin; S/H; Lmin/Lmax; Us/Uh; J1/J3; aperture/Gray-coherence allowances; per-port Cmin/Cmax and interconnect model; exact loaded timing/electrical results; and margins for payload, control and local paths. Null or missing values remain unspecified, never zero.

A load profile is acceptable only after its electrical checks, local timing, all receiver payload/control inequalities and the existing reset/CDC requirements are met. Maximum tested capacitance is not automatically maximum acceptable capacitance. Changing the implementation, voltage/temperature range, loading or clock assumptions invalidates reuse unless the affected bounds are requalified.

Evidence: FIFO_Payload_Bounds_Results.md, FIFO_CDC_Closure_Review.md and the corresponding archived extracted/clock reports. Reporting semantics: https://opensta.readthedocs.io/en/latest/Commands/ (set_load, set_output_delay, set_clock_uncertainty). The installed tool's syntax takes precedence over newer documentation.
