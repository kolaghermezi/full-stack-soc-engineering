# fifo_sync Formal Verification

## Configuration
- DUT: rtl/common/fifo_sync.sv
- Harness: formal/fifo_sync/fifo_sync_formal.sv
- Engine: SymbiYosys / SMTBMC / Z3
- Formal configuration: 8-bit data, 4-entry FIFO

## Results

### Bounded Model Checking
- Depth: 10
- Status: PASS
- Runtime: 23 seconds
- No counterexample within the checked bound

### Coverage
- Depth: 24
- Status: PASS
- Runtime: 26 seconds
- Four of four cover properties reached
- Witness steps: 5, 7, 11, 15
- Four VCD traces generated

### Outstanding
- Depth-16 BMC timed out after 180 seconds
- Depth-40 inductive proof not completed
- Unbounded correctness is not established
- Formal scalability requires further work

## Conclusion
Bounded assertion checking and all requested
coverage scenarios passed under the modeled
assumptions.

Formal verification is partially complete,
not unbounded-proof signoff.

## Refactored Formal Verification

Harness:
formal/fifo_sync/fifo_sync_formal_split.sv

### Control Properties
- Task: fifo_sync_control_prove.sby
- Engine: SMTBMC / Z3
- Method: k-induction
- Depth: 12
- Base case: PASS
- Induction: PASS
- Runtime: 1 second
- Result: Unbounded proof of enabled control assertions,
  subject to the formal assumptions.

### Data Integrity
- Task: fifo_sync_data_bmc10.sby
- FORMAL_DATA enabled
- Method: bounded model checking
- Depth: 10
- Runtime: 21 seconds
- Result: PASS
- Limitation: Unbounded data-integrity proof pending.

### Outstanding
- Control-only coverage regression pending.
- Complete unbounded data-integrity proof pending.

### Refactored Control Coverage
- Task: fifo_sync_control_cover24.sby
- Method: cover
- Depth: 24
- Engine: SMTBMC / Z3
- Runtime: 1 second
- Result: PASS
- Four of four coverage statements reached
- Witness steps: 5, 7, 11, 15
- Traces: trace0.vcd through trace3.vcd

### Refactored Formal Regression Summary
- Control k-induction: PASS
- Data-integrity BMC depth 10: PASS
- Control coverage depth 24: PASS

Control assertions are proven for unbounded execution
under the modeled assumptions.

Data-integrity correctness remains bounded.

## Unbounded Data-Integrity Verification

Date: 2026-11-27

DUT configuration:
- DATA_WIDTH: 8
- DEPTH: 4

Method:
- Symbolic tracked-transaction verification
- Verification-only instrumented FIFO
- Explicit physical-memory correspondence invariants
- SMTBMC / Z3
- K-induction depth: 16

Results:
- Base case: PASS
- Induction: PASS
- Runtime: 2 seconds
- Overall: PASS (rc=0)

Scope:
- Unbounded proof of enabled tracked-transaction assertions.
- Instrumented RTL contains observation-only modifications.
- Separate RTL equivalence proof not yet completed.
- Other parameter configurations require verification.

Outstanding:
- Instrumented tracked-transaction coverage.
- Formal equivalence confirmation.

### Instrumented Tracked-Transaction Coverage

Task: fifo_sync_tracked_cover_instrumented.sby
Date: 2026-11-27

Configuration:
- DATA_WIDTH = 8
- DEPTH = 4
- Cover depth = 32
- Solver = Z3

Results:
- Captured transaction delivered: PASS (step 7)
- Simultaneous read/write capture delivered: PASS (step 9)
- Total coverage statements reached: 2/2
- Overall: PASS (rc=0)

Note:
The earlier outstanding item for instrumented coverage
has now been completed.

Remaining:
- Independent equivalence check between production and
  instrumented FIFO implementations.
- Representative parameter-configuration verification.

## Production / Instrumented FIFO Equivalence

Date: 2026-11-27

Configuration:
- DATA_WIDTH = 8
- DEPTH = 4

Formal miter:
- fifo_sync_equiv_miter.sv

Engine:
- ABC PDR, SymbiYosys

Proof:
- All six functional outputs compared
- Initial synchronous reset modeled
- Arbitrary subsequent input activity
- Unbounded property proof: PASS
- Runtime: 16 seconds
- Exit code: 0

Coverage:
- Both equivalence cover statements reached
- Witness step: 7
- Result: PASS

Conclusion:
The production and observation-only instrumented
FIFO implementations are functionally equivalent
for the verified configuration and reset assumptions.

Remaining limitations:
- Other parameter configurations are not yet proven.
- Simulation, lint, and physical-design signoff are
  independent requirements.

## Section 12 — Synthesis and SKY130 Mapping

Date: 2026-11-27
RTL: rtl/common/fifo_sync.sv
Technology: SKY130 HD
Corner: Typical, 25 C, 1.80 V
Tool: Yosys 0.52

Generic synthesis:
- 8x1: PASS, 22 cells
- 8x4: PASS, 103 cells
- 8x5: PASS, 141 cells
- 8x16: PASS, 361 cells
- 32x16: PASS, 1129 cells

SKY130 technology mapping:
- 8x4: PASS, 118 cells, 1761.6896 um^2
- 8x5: PASS, 157 cells, 2150.8128 um^2
- 32x16: PASS, 967 cells, 20791.1904 um^2

All mapped configurations:
- Yosys structural check: 0 problems
- Unmapped or non-SKY130 cell types: 0
- Storage implemented with enabled flip-flops

Notes:
- Area is synthesized standard-cell area, not core area.
- No placement, routing, parasitic extraction, or STA signoff.
- Specialized lpflow_* cell suitability requires review.
- Parameter-specific functional verification remains outstanding.

Artifacts:
- reports/synthesis/fifo_sync/
- reports/synthesis/fifo_sync/sky130/

### Clean SKY130 HD Technology Mapping

Date: 2026-11-27
Tool: Yosys 0.52
Library: sky130_fd_sc_hd
Corner: Typical, 25 C, 1.80 V

Configuration   Cells   Mapped area (um^2)
8x4             118     1761.6896
8x5             156     2148.3104
32x16           967     20791.1904

All three configurations:
- Synthesis completed successfully
- Structural check: 0 problems
- Unmapped generic cells: 0
- lpflow isolation cells: 0

Compared with original mapping:
- 8x4: unchanged
- 8x5: one fewer cell; area reduced by 2.5024 um^2
- 32x16: same area and cell count

Conclusion:
Clean SKY130 HD synthesis and mapped-area
characterization completed successfully.

Outstanding:
- Post-synthesis functional equivalence
- Static timing analysis
- Placement/routing and physical signoff
