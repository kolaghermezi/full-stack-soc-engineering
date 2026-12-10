# Receiver budget and output-load evidence

Save FIFO_Receiver_Budget.zip under reports/review in the project. In the OpenLane container:

```bash
python3 -m zipfile -e \
  "$FIFO_REVIEW_ROOT/reports/review/FIFO_Receiver_Budget.zip" \
  "$FIFO_REVIEW_ROOT/reports/review"
python3 "$FIFO_REVIEW_ROOT/reports/review/fifo_receiver_budget/run.py"
```

The runner creates 75 separate STA cases: five candidate external pin loads on all 36 outputs times the existing 15 cell/RC combinations. It reuses the accepted STA setup and extracted SPEFs. The only additional annotation is set_load in each disposable reporting process. It does not write design databases, netlists, DEF or modified SDC. All tracked design/constraint/library/SPEF inputs are hashed before and after execution.

Expected inventory: 140 timing records per case (128 payload, eight control and four domain), 10,500 total. Candidate loads are 0/5/10/20/50 fF per output, not actual receiver assumptions. Processes stop on missing/incomplete records or wrong capacitance units. Electrical or timing violations are preserved for review and do not stop characterization of other loads. Thus process-complete is not a load-profile acceptance verdict.

The results include per-path CSV, per-load extrema, electrical row counts, warnings, raw logs and input hashes. Return the generated receiver_budget_results_<timestamp>.zip under reports/review/receiver_budget_runs. Interpretation and numerical acceptance require review against the contract in RECEIVER_BUDGET.md.

Local validation: Python 3.6 grammar, Tcl command completeness, and parsing of all 128 per-bit records in existing SS cold/max-RC and FF cold/min-RC payload logs. Actual loaded OpenROAD runs require the user's routed database and OpenLane tools. The package has not fabricated a nonzero load rating.
