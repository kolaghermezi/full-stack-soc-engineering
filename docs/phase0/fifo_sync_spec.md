# Synchronous FIFO Specification

## 1. Purpose

`fifo_sync` is a reusable, synthesizable synchronous FIFO intended for use
throughout the SoC RTL library.

The module stores data in first-in, first-out order and operates entirely
within a single clock domain.

The design is intended to be:

- parameterizable
- synthesizable
- reusable across multiple SoC subsystems
- independently verifiable
- suitable for later FPGA and ASIC implementation

---

## 2. Parameters

### DATA_WIDTH

Width of each stored FIFO entry, in bits.

Default:

DATA_WIDTH = 32

Requirements:

DATA_WIDTH >= 1

### DEPTH

Number of entries that may be stored in the FIFO.

Default:

DEPTH = 16

Requirements:

DEPTH >= 2

The implementation should support both power-of-two and non-power-of-two
depths.

---

## 3. Clock and Reset

### clk

Single synchronous clock input.

All state transitions occur on the rising edge of `clk`.

### rst_n

Active-low synchronous reset.

When `rst_n == 0`, the FIFO shall return to its reset state on the next
rising clock edge.

Reset state:

- occupancy = 0
- empty = 1
- full = 0
- read pointer = 0
- write pointer = 0
- output data = 0

---

## 4. Interface

### Write-side interface

- `in_valid`
- `in_ready`
- `in_data`

A write transaction occurs when:

write_fire = in_valid && in_ready

### Read-side interface

- `out_valid`
- `out_ready`
- `out_data`

A read transaction occurs when:

read_fire = out_valid && out_ready

---

## 5. FIFO Status

### empty

Asserted when occupancy is zero.

empty = (occupancy == 0)

### full

Asserted when occupancy equals DEPTH.

full = (occupancy == DEPTH)

### occupancy

Represents the number of valid entries currently stored in the FIFO.

Valid range:

0 <= occupancy <= DEPTH

---

## 6. Write Behavior

When:

in_valid == 1
and
in_ready == 1

the input data shall be written into the FIFO at the current write pointer.

After a successful write:

- the write pointer advances
- occupancy increments unless a read also occurs during the same cycle

If the FIFO is full, `in_ready` shall be deasserted.

---

## 7. Read Behavior

When:

out_valid == 1
and
out_ready == 1

the oldest valid FIFO entry shall be consumed.

After a successful read:

- the read pointer advances
- occupancy decrements unless a write also occurs during the same cycle

The design shall preserve FIFO ordering.

---

## 8. Simultaneous Read and Write

If a valid write and valid read occur in the same cycle:

- one element is inserted
- one element is removed
- occupancy remains unchanged
- both pointers advance

---

## 9. Pointer Wraparound

Read and write pointers shall explicitly wrap from:

DEPTH - 1

to:

0

This must work correctly for non-power-of-two DEPTH values.

---

## 10. Ordering Requirement

For any two accepted writes A and B:

If A is accepted before B, then A must be read before B.

No data may be:

- lost
- duplicated
- reordered
- corrupted

---

## 11. Overflow and Underflow Behavior

### Overflow attempt

If the FIFO is full and the producer asserts `in_valid`:

- no write occurs
- occupancy remains unchanged
- write pointer remains unchanged

### Underflow attempt

If the FIFO is empty and the consumer asserts `out_ready`:

- no read occurs
- occupancy remains unchanged
- read pointer remains unchanged

---

## 12. Implementation Requirements

The FIFO shall use:

- parameterized data width
- parameterized depth
- explicit read and write pointers
- an occupancy counter
- explicit pointer wraparound
- synthesizable SystemVerilog

The implementation shall not rely on DEPTH being a power of two.

---

## 13. Verification Requirements

The verification environment shall include:

- directed tests
- randomized stimulus
- self-checking scoreboard
- independent behavioral reference model
- parameter sweep tests
- assertions
- formal properties where practical

Directed tests shall include:

- reset
- single write/read
- multiple ordered writes and reads
- fill to full
- drain to empty
- overflow attempt
- underflow attempt
- simultaneous read/write
- pointer wraparound
- repeated pointer wraparound
- non-power-of-two depth

---

## 14. Required Assertions

The following properties shall be checked:

- occupancy never exceeds DEPTH
- occupancy never underflows
- empty implies occupancy == 0
- full implies occupancy == DEPTH
- accepted write is impossible when full
- accepted read is impossible when empty
- write-only cycle increments occupancy
- read-only cycle decrements occupancy
- simultaneous read/write leaves occupancy unchanged

---

## 15. Synthesis Characterization

The FIFO shall be synthesized for multiple configurations.

Suggested configurations:

- DATA_WIDTH=8, DEPTH=4
- DATA_WIDTH=16, DEPTH=8
- DATA_WIDTH=32, DEPTH=16
- DATA_WIDTH=32, DEPTH=37
- DATA_WIDTH=64, DEPTH=64

Record:

- generic cell count
- register count
- memory bits
- mapped area when available
- maximum clock frequency when available

---

## 16. Known Limitations

Initial version:

- single clock domain only
- no ECC
- no width conversion
- no asynchronous clock crossing
- no programmable almost-full/almost-empty thresholds
- no first-word-fall-through mode