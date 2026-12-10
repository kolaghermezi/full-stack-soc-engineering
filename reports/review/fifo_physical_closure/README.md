# Physical CDC and reusable FIFO integration closure

Run this reporting package in the OpenLane container, using the existing `FIFO_REVIEW_ROOT` and `FIFO_PDK` environment variables. Download the ZIP into `$FIFO_REVIEW_ROOT/reports/review` (the same folder visible through Windows at `\\wsl$\Ubuntu\home\mcjesus_abernathy\ca_soc_engineering\full-stack-soc\reports\review`).

```bash
python3 -m zipfile -e \
  "$FIFO_REVIEW_ROOT/reports/review/FIFO_Physical_CDC.zip" \
  "$FIFO_REVIEW_ROOT/reports/review"

python3 "$FIFO_REVIEW_ROOT/reports/review/fifo_physical_closure/run.py"
```

The runner validates the prior accepted input fingerprints before starting, hashes the live routed ODB, all SPEFs and Liberty inputs, and checks tracked files remain unchanged afterward. It creates timestamped logs and a result ZIP under `reports/review/physical_cdc_runs`. Existing implementation and constraints are not rewritten. The accepted STA script is sourced unchanged and applies its existing constraints/protection in the reporting process. No additional timing exceptions, repairs, placement or routing commands are introduced.

Expected report inventory: 15 cases, 10 Gray crossing max paths and 20 interstage paths per case, 450 timing records total. A completed survey is not automatically an accepted physical CDC implementation. The reviewer must inspect the raw paths, clock-latency evidence, connectivity and reset cones, then compare them with explicit integration requirements. Crossing hold exceptions remain in place; crossing minimum flight and exact bus skew are not measured.

The source-clock-pin reference in crossing reports is deliberate: `-ignore_clock_latency` suppresses crossing launch insertion. Crossing `root_to_endpoint_ns` is blank; `clock_pin_to_endpoint_ns` is populated. Do not compare crossing `arrival_ns` to a root-referenced clock budget without accounting for launch insertion. The clock-latency report is optional and clearly flagged if unsupported by the installed tool.

The integration contract covers coordinated synchronous reset, capture rules, receiver setup/hold inequalities, Gray coherence review and metastability qualification. Null fields in the JSON requirements file are integration obligations, not zero-valued assumptions. No MTBF/FIT target or receiver load was invented.

Validation here: Python 3.6 grammar check, Tcl command completeness check, and parser checks against the existing SS cold/max-RC and FF cold/min-RC archived logs (30 records each). OpenROAD has not been executed in this workspace. Actual measurements require the user's routed database and installed OpenLane tools.

Return the generated `physical_cdc_results_<timestamp>.zip` for review.
