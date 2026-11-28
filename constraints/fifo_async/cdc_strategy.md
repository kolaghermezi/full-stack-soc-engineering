# FIFO CDC Timing Strategy

## Design
Top: fifo_async
Default: DATA_WIDTH=32, DEPTH=16
Gray pointer width: 5 bits

## Clock targets (illustrative)
wr_clk: 10.000 ns
rd_clk: 14.000 ns

## CDC source-to-first-stage constraints

WRITE -> READ:
wr_ptr_gray[*] -> wr_ptr_gray_sync1[*]
Initial maximum data path objective: <= 10 ns.

READ -> WRITE:
rd_ptr_gray[*] -> rd_ptr_gray_sync1[*]
Initial maximum data path objective: <= 14 ns.

Constraints must be applied to actual mapped register
pins using syntax supported by the installed STA tool.

## Synchronous timing

Do not false-path:
- wr_ptr_gray_sync1 -> wr_ptr_gray_sync2
- rd_ptr_gray_sync1 -> rd_ptr_gray_sync2
- sync2 -> full/empty comparison logic
- write/read pointer increment logic

## Physical CDC requirements

- Keep synchronizer stages close together.
- Preserve two independent destination FF stages.
- Ensure no combinational logic between sync1 and sync2.
- Check bus skew and source-to-sync1 maximum delay.
- Estimate MTBF using actual cells and operating conditions.
- Review reset sequencing and quiescence requirements.

## Implementation-specific work remaining

- Select technology Liberty library.
- Map register names to cell Q/D pins.
- Verify accepted STA exception syntax.
- Confirm matched constraint endpoints.
- Verify no conflicting broad clock-group exceptions.
- Define input/output timing budgets.
- Perform pre-layout STA.
- Perform post-layout CDC timing/signoff later.

## Status
Timing strategy documented.
Physical and STA constraint validation pending.
