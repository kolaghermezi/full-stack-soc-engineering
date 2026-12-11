# Registered stream-crossbar reference subsystem

## Structure

stream_crossbar_system connects one register_slice per input, the existing
stream_crossbar, and one register_slice per output. Default dimensions are
2 inputs, 2 outputs, and 32-bit payloads. Lane 0 uses the lowest packed slices.
Ingress entries store destination and payload together.

## Interface contract

- Transfers occur on rising clock edges with valid, ready, and rst_n high.
- Producers hold valid, destination, and payload stable while stalled.
- Invalid destinations are refused at the external inputs.
- Minimum acceptance-to-delivery latency is two clock periods.
- Under favorable traffic and readiness, each output supports one transfer
  per cycle after pipeline fill.
- Storage capacity is INPUTS + OUTPUTS payload entries, subject to routing.
- Ready propagates combinationally through elastic storage and the crossbar.
  This top does not provide a fully registered backward ready path.
- Ordering is preserved per source and destination. Different destinations
  can observe transactions from one source in a different global order.
- Arbitration advances on admission to an egress slice, which can precede
  external sink consumption.
- Reset is active-low and must span at least one rising edge. Storage resets
  synchronously; external input-ready and output-valid are masked during reset.
  Reset discards in-flight transactions. Data is unspecified when valid is low.
- All interfaces share one clock domain. There is no CDC/reset synchronization,
  packet locking, multicast, AXI conversion, CPU, or DMA.

## Validation

Run from the repository root:

    python3 scripts/integration/stream_crossbar/run.py

The runner tests six geometries with seeds 1, 42, and 12345. It checks routing,
payload correspondence, per-source/per-destination ordering, loss/duplication,
minimum latency, output stability under stalls, simultaneous traffic, invalid
destinations where encodings exist, drain, and reset with buffered traffic.

Raw logs, commands, source snapshots, and summaries remain under
reports/integration/stream_crossbar/. No ZIP is generated.

After a successful run, a compact tool/version, source-hash, and result record
is written to docs/integration/stream_crossbar_system_validation.json for commit.
Its hashes identify the exact RTL and testbench validated. If those sources
change, rerun validation before relying on that record.

## Acceptance boundary

This is a reference subsystem, not the final SoC. Simulation does not constitute
an unbounded formal proof. Existing standalone crossbar timing applies to its
original routed artifact; it does not establish timing for this larger design.

Subsystem synthesis, mapped equivalence, physical implementation, and timing
qualification remain pending. The earlier 100 MHz interface budget is a candidate
contract for this top and must be checked against its own implementation.
