# Asynchronous FIFO Specification

## Purpose

`fifo_async` transfers ordered data from a write clock domain to an
independent read clock domain.

The write and read clocks may have unrelated frequencies and phase
relationships.

## Parameters

- `DATA_WIDTH`
  - Width of each FIFO entry.
  - Must be >= 1.

- `DEPTH`
  - Number of entries stored by the FIFO.
  - Must be a power of two.
  - Initial library implementation requires DEPTH >= 4.

## Write-domain interface

Inputs:

- `wr_clk`
- `wr_rst_n`
- `in_valid`
- `in_data[DATA_WIDTH-1:0]`

Outputs:

- `in_ready`
- `full`

A write is accepted when:

    write_fire = in_valid && in_ready

## Read-domain interface

Inputs:

- `rd_clk`
- `rd_rst_n`
- `out_ready`

Outputs:

- `out_valid`
- `out_data[DATA_WIDTH-1:0]`
- `empty`

A read is accepted when:

    read_fire = out_valid && out_ready

## Functional requirements

1. Accepted writes shall be returned in FIFO order.
2. Accepted data shall not be duplicated.
3. Accepted data shall not be corrupted.
4. Accepted data shall not be silently lost.
5. Writes shall not overwrite unread entries.
6. Reads shall not consume nonexistent entries.
7. `full` shall be generated entirely in the write clock domain.
8. `empty` shall be generated entirely in the read clock domain.
9. Multi-bit binary pointers shall not be directly synchronized between
   clock domains.
10. Gray-coded pointers shall be used for pointer CDC.
11. Each transferred Gray pointer shall pass through a two-flop
    synchronizer before being used by the destination domain.
12. Memory write operations shall occur only in the write domain.
13. Memory read operations shall occur only in the read domain.

## Clock-domain-crossing architecture

Write domain:

    wr_ptr_bin
        |
        v
    binary-to-Gray
        |
        v
    wr_ptr_gray
        |
        | CDC
        v
    read-domain two-flop synchronizer

Read domain:

    rd_ptr_bin
        |
        v
    binary-to-Gray
        |
        v
    rd_ptr_gray
        |
        | CDC
        v
    write-domain two-flop synchronizer

## Empty detection

The read domain determines empty using its next/current read pointer and
the synchronized copy of the write Gray pointer.

The read domain must not directly inspect the unsynchronized write pointer.

## Full detection

The write domain determines full using its next write pointer and the
synchronized copy of the read Gray pointer.

The write domain must not directly inspect the unsynchronized read pointer.

## Reset contract

The FIFO provides one reset associated with each clock domain:

- `wr_rst_n`
- `rd_rst_n`

Reset initializes the corresponding local pointer, Gray pointer,
synchronizer state, and status state.

System-level use must reset both sides before relying on FIFO contents.
Resetting only one side invalidates any previously stored FIFO contents.

## Verification requirements

The block shall be checked using:

1. RTL lint.
2. Directed dual-clock simulation.
3. Randomized simulation using independently varied write/read traffic.
4. An independent behavioral reference model.
5. Different write/read clock-frequency ratios.
6. Different relative clock phases.
7. Pointer wraparound testing.
8. Full and empty boundary testing.
9. Simultaneous independent-domain activity.
10. Assertions and formal properties where practical.
11. CDC-specific structural reasoning.
12. Synthesis characterization across representative parameter values.