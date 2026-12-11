# Stream-crossbar engineering checkpoint

## Registered reference subsystem

- Six configurations; three simulation seeds each: 18 passing simulations.
- Six generic synthesis configurations passed.
- Six Sky130 HD TT standard-cell mappings passed.
- Six reset-aware interface equivalence proofs passed.
- Six output-transfer cover jobs passed.

The interface equivalence comparison checks ready and valid outside reset,
and payload when the corresponding output is valid. It assumes an initial
sampled active-low reset.

## Standalone crossbar evidence

Compact retained safety/cover, fairness, simulation, extracted PVT timing,
pulse-width, and interface-budget results are saved in stream_crossbar_evidence/.
These refer to the original standalone artifacts.

## Remaining work

- Subsystem physical implementation, extraction, and timing qualification.
- Equivalence following physical netlist changes.
- Standard-cell/implemented area and PPA characterization.
- Power estimates with documented activity assumptions.
- Combined regression and eventual integration into the actual SoC.
- Applicable power-connectivity and physical-signoff checks.

Standalone crossbar physical results do not qualify the larger subsystem.
This checkpoint is not a declaration of full-SoC acceptance or tapeout readiness.
