# Focused clock insertion evidence

Save FIFO_Clock_Insertion.zip under the project's reports/review folder. In the existing OpenLane container:

```bash
python3 -m zipfile -e \
  "$FIFO_REVIEW_ROOT/reports/review/FIFO_Clock_Insertion.zip" \
  "$FIFO_REVIEW_ROOT/reports/review"
python3 "$FIFO_REVIEW_ROOT/reports/review/fifo_clock_insertion/run.py"
```

Expected inventory: 30 distinct source/first/second clock pins, min and max rising-clock path reports at each pin, across 15 cases. Only reporting is added. Existing constraints, implementation, input hashes and cross-clock exceptions are preserved. Output is a new timestamped archive under reports/review/clock_insertion_runs.

The installed tool lacks report_clock_latency. This follow-up uses report_path to examine paths at actual clock pins instead. If the installed command is unavailable or rejects its options, the runner archives the diagnostic and stops; it does not modify the design or silently accept missing evidence.

A process-complete flag verifies execution and section inventory. It does not certify nonempty clock paths or a coherence bound; those need raw-report review.

Validated locally: Python 3.6 grammar, Tcl command completeness, archive integrity. The new OpenROAD commands have not been executed in this workspace. Return the generated clock_insertion_results_<timestamp>.zip.
