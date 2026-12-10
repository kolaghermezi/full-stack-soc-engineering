# Run the supplemental assumptions audit

Extract this archive into `$FIFO_REVIEW_ROOT/reports/review/` so that `assumptions_audit/` is created there.

Inside the existing OpenLane container:

```bash
python3 "$FIFO_REVIEW_ROOT/reports/review/assumptions_audit/run_assumptions_audit.py"
```

The runner verifies that the audited RTL, active SDC, STA script, final netlist and DEF still match the supplied snapshot. It runs two diagnostic timing cases against the existing final ODB and matching SPEFs; it does not reroute or extract again. Sources and constraints are not modified. The baseline STA source creates fresh case directories; the runner writes timestamped logs and a result ZIP.

Attach the printed `assumptions_results_*.zip`. Supplemental timing failures must be classified, particularly memory payload crossings, before changing constraints.

Execution prerequisites: Python 3, OpenROAD, the original project/PDK, and FIFO_REVIEW_ROOT/FIFO_PDK set in the container. OpenROAD execution was not available in the author's analysis environment; Python syntax and Tcl parsing were checked, but the supplemental tool run is still pending.
