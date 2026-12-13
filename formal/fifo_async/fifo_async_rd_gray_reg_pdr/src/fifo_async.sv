`timescale 1ns/1ps                                              // Define simulation time unit as 1 ns and simulation precision as 1 ps.

`default_nettype none                                           // Prevent accidental creation of implicit one-bit wires caused by misspelled signal names.

module fifo_async #(                                            // Begin declaration of the reusable asynchronous FIFO module.

    parameter int unsigned DATA_WIDTH = 32,                     // Define width, in bits, of every FIFO data element.

    parameter int unsigned DEPTH      = 16                      // Define total number of entries physically stored by the FIFO.

)(                                                              // Begin module port declaration.

    // ========================================================================

    // Write-clock-domain interface

    // ========================================================================

    input  logic                  wr_clk,                       // Clock governing all write-side state and write-side CDC logic.

    input  logic                  wr_rst_n,                     // Active-low synchronous reset associated with the write clock domain.

    input  logic                  in_valid,                     // Producer asserts this when in_data contains a valid element to enqueue.

    output logic                  in_ready,                     // FIFO asserts this when the write domain can safely accept another element.

    input  logic [DATA_WIDTH-1:0] in_data,                      // DATA_WIDTH-bit payload presented by the producer for storage.

    output logic                  full,                         // Write-domain status flag indicating no additional entry can currently be accepted.

    // ========================================================================

    // Read-clock-domain interface

    // ========================================================================

    input  logic                  rd_clk,                       // Clock governing all read-side state and read-side CDC logic.

    input  logic                  rd_rst_n,                     // Active-low synchronous reset associated with the read clock domain.

    output logic                  out_valid,                    // FIFO asserts this when the current out_data value represents a valid stored element.

    input  logic                  out_ready,                    // Consumer asserts this when it is ready to accept the current FIFO head element.

    output logic [DATA_WIDTH-1:0] out_data,                     // Current FIFO head element presented to the consumer.

    output logic                  empty                         // Read-domain status flag indicating no readable element is currently known to be available.


`ifdef FORMAL

    // ========================================================================
    // Write-domain formal observation ports
    // ========================================================================

    ,
    output wire [$clog2(DEPTH):0] formal_wr_ptr_bin,
    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray,
    output wire                   formal_write_fire,
    output wire [$clog2(DEPTH):0] formal_wr_ptr_bin_next,
    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray_next,

    // ========================================================================
    // Read-domain formal observation ports
    // ========================================================================

    output wire [$clog2(DEPTH):0] formal_rd_ptr_bin,
    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray,
    output wire                   formal_read_fire,
    output wire [$clog2(DEPTH):0] formal_rd_ptr_bin_next,
    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray_next

`endif

);                                                              // End module port declaration.

    // ========================================================================

    // Derived geometry

    // ========================================================================

    //

    // DEPTH is intentionally constrained to a power of two.

    //

    // Example:

    //

    //      DEPTH = 16

    //

    //      ADDR_WIDTH = log2(16) = 4

    //

    // Four bits select one of the sixteen physical memory entries.

    //

    // The logical FIFO pointer requires ONE EXTRA BIT:

    //

    //      PTR_WIDTH = ADDR_WIDTH + 1 = 5

    //

    // That extra logical state is needed to distinguish:

    //

    //      same address because FIFO is EMPTY

    //

    // from:

    //

    //      same address because write pointer has wrapped and FIFO is FULL.

    // ========================================================================

    localparam int unsigned ADDR_WIDTH =                      // Declare number of bits required to address FIFO storage.

        $clog2(DEPTH);                                        // Power-of-two DEPTH means clog2 exactly represents memory-address width.

    localparam int unsigned PTR_WIDTH =                       // Declare width of the binary and Gray-code logical pointers.

        ADDR_WIDTH + 1;                                       // Add one wrap/history bit beyond the physical RAM-address width.

    // ========================================================================

    // Parameter legality checking

    // ========================================================================

    //

    // These checks are primarily intended for simulation/elaboration.

    //

    // The Gray-code full-detection method used below assumes a power-of-two

    // FIFO depth.

    // ========================================================================

    initial begin                                             // Execute configuration checks once when the design is elaborated.

        if (DATA_WIDTH < 1) begin                             // Detect an impossible zero-width data configuration.

            $fatal(                                          // Stop elaboration/simulation because the module cannot operate correctly.

                1,                                           // Return a nonzero failure status.

                "fifo_async: DATA_WIDTH must be >= 1"         // Explain the invalid parameter to the developer.

            );                                               // End fatal diagnostic.

        end                                                  // End DATA_WIDTH legality check.

        if (DEPTH < 4) begin                                 // Require enough address bits for the standard two-MSB Gray full comparison.

            $fatal(                                          // Abort because this implementation intentionally supports DEPTH >= 4.

                1,                                           // Return a nonzero failure code.

                "fifo_async: DEPTH must be >= 4"              // Explain minimum FIFO depth requirement.

            );                                               // End fatal diagnostic.

        end                                                  // End minimum-depth check.

        if ((DEPTH & (DEPTH - 1)) != 0) begin                // Power-of-two integers have exactly one set bit, making this expression zero.

            $fatal(                                          // Abort because arbitrary non-power-of-two depths are not legal for this architecture.

                1,                                           // Return a nonzero failure status.

                "fifo_async: DEPTH must be a power of two"    // Explain the architectural depth restriction.

            );                                               // End fatal diagnostic.

        end                                                  // End power-of-two depth check.

    end                                                      // End parameter validation block.

    // ========================================================================

    // Dual-port FIFO storage

    // ========================================================================

    //

    // The memory itself is shared between the two domains:

    //

    //      write port -> wr_clk domain

    //      read address -> rd_clk domain

    //

    // Only the write domain modifies storage contents.

    //

    // The read side uses show-ahead/FWFT semantics:

    //

    //      out_valid == 1

    //

    // means:

    //

    //      out_data ALREADY represents the current FIFO head.

    //

    // This makes the external ready/valid interface behave conventionally:

    // out_data remains associated with the current element until a read

    // handshake advances the read pointer.

    // ========================================================================

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];                   // Declare DEPTH entries, each containing DATA_WIDTH bits.

    // ========================================================================

    // Write-domain binary pointer state

    // ========================================================================

    logic [PTR_WIDTH-1:0] wr_ptr_bin;                         // Current binary write pointer including the extra wrap-state bit.

    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;                    // Combinationally calculated binary write pointer for the next wr_clk edge.

    // ========================================================================

    // Write-domain Gray pointer state

    // ========================================================================

    logic [PTR_WIDTH-1:0] wr_ptr_gray;                        // Current write pointer encoded in Gray code for safe CDC transfer.

    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;                   // Gray-coded representation of wr_ptr_bin_next.

    // ========================================================================

    // Read-domain binary pointer state

    // ========================================================================

    logic [PTR_WIDTH-1:0] rd_ptr_bin;                         // Current binary read pointer including the extra wrap-state bit.

    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;                    // Combinationally calculated binary read pointer for the next rd_clk edge.

    // ========================================================================

    // Read-domain Gray pointer state

    // ========================================================================

    logic [PTR_WIDTH-1:0] rd_ptr_gray;                        // Current read pointer encoded in Gray code for safe CDC transfer.

    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;                   // Gray-coded representation of rd_ptr_bin_next.

    // ========================================================================

    // Read-pointer synchronization into the WRITE domain

    // ========================================================================

    //

    // rd_ptr_gray originates in rd_clk.

    //

    // It therefore MUST NOT be consumed directly by write-domain logic.

    //

    // The pointer travels through two write-clocked registers:

    //

    //      rd_ptr_gray

    //          |

    //          v

    //      sync stage 1

    //          |

    //          v

    //      sync stage 2

    //          |

    //          v

    //      write-domain full detection

    //

    // The ASYNC_REG attributes communicate synchronizer intent to synthesis /

    // physical-design tools that understand this convention.

    // ========================================================================

    (* ASYNC_REG = "TRUE" *)

    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync1;                   // First synchronization stage for read pointer entering write domain.

    (* ASYNC_REG = "TRUE" *)

    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync2;                   // Second synchronization stage and safe write-domain copy of read pointer.

    // ========================================================================

    // Write-pointer synchronization into the READ domain

    // ========================================================================

    (* ASYNC_REG = "TRUE" *)

    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync1;                   // First synchronization stage for write pointer entering read domain.

    (* ASYNC_REG = "TRUE" *)

    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync2;                   // Second synchronization stage and safe read-domain copy of write pointer.

    // ========================================================================

    // Local status next-state signals

    // ========================================================================

    logic full_next;                                          // Predicted write-domain full status after the next write-domain state update.

    logic empty_next;                                         // Predicted read-domain empty status after the next read-domain state update.

    // ========================================================================

    // Handshake events

    // ========================================================================

    //

    // Neither a request nor a ready/valid indication alone constitutes a FIFO

    // transaction.

    //

    // A state-changing operation occurs only on a successful handshake.

    // ========================================================================

    logic write_fire;                                         // Asserted when one element is accepted into the FIFO on wr_clk.

    logic read_fire;                                          // Asserted when one element is consumed from the FIFO on rd_clk.


    // ========================================================================
    // FORMAL-only observation connections
    // ========================================================================
    //
    // Yosys formal does not reliably resolve simulator-style hierarchical
    // references such as dut.wr_ptr_bin from an external harness.  These
    // outputs explicitly expose only the internal write-domain state required
    // by the proof and disappear completely when FORMAL is not defined.
    //
    // Normal simulation and synthesis therefore retain the ordinary FIFO
    // interface without these verification-only observation ports.
    // ========================================================================

`ifdef FORMAL

    assign formal_wr_ptr_bin = wr_ptr_bin;                       // Export the actual registered binary write pointer.

    assign formal_wr_ptr_gray = wr_ptr_gray;                     // Export the actual registered Gray-coded write pointer.

    assign formal_write_fire = write_fire;                       // Export the actual internal accepted-write event.

    assign formal_wr_ptr_bin_next  = wr_ptr_bin_next;
    assign formal_wr_ptr_gray_next = wr_ptr_gray_next;

`endif


`ifdef FORMAL

    // ========================================================================
    // Read-domain formal observation assignments
    // ========================================================================

    // Expose the actual binary read-pointer register.
    assign formal_rd_ptr_bin = rd_ptr_bin;

    // Expose the actual Gray-coded read-pointer register.
    assign formal_rd_ptr_gray = rd_ptr_gray;

    // Expose the actual internal accepted-read indication.
    assign formal_read_fire = read_fire;

    // Expose the combinationally calculated binary next state.
    assign formal_rd_ptr_bin_next = rd_ptr_bin_next;

    // Expose the combinationally calculated Gray-code next state.
    assign formal_rd_ptr_gray_next = rd_ptr_gray_next;

`endif

    // ========================================================================

    // Write-side ready/valid contract

    // ========================================================================

    always_comb begin                                         // Continuously derive write-interface handshake state.

        in_ready = !full;                                     // The producer may write whenever the FIFO is not currently full.

        write_fire = in_valid && in_ready;                    // A write occurs only when producer-valid and FIFO-ready are both asserted.

    end                                                      // End write-interface combinational logic.

    // ========================================================================

    // Read-side ready/valid contract

    // ========================================================================

    always_comb begin                                         // Continuously derive read-interface handshake state.

        out_valid = !empty;                                   // A valid element is available whenever the read domain does not consider the FIFO empty.

        read_fire = out_valid && out_ready;                   // A read occurs only when FIFO-valid and consumer-ready are both asserted.

    end                                                      // End read-interface combinational logic.

    // ========================================================================

    // First-word-fall-through / show-ahead read datapath

    // ========================================================================

    //

    // The lower ADDR_WIDTH bits select the physical memory entry.

    //

    // The extra pointer bit is NOT part of the RAM address.

    //

    // When out_valid == 0, out_data is logically don't-care.

    //

    // When out_valid == 1, out_data represents the oldest unconsumed FIFO

    // entry and remains associated with that entry until read_fire advances

    // rd_ptr_bin.

    // ========================================================================

    always_comb begin                                         // Continuously expose the entry addressed by the current read pointer.

        out_data = mem[rd_ptr_bin[ADDR_WIDTH-1:0]];           // Present the current FIFO-head memory location to the consumer.

    end                                                      // End show-ahead read datapath.

    // ========================================================================

    // WRITE-domain next-pointer calculation

    // ========================================================================

    //

    // Binary arithmetic is used LOCALLY because incrementing binary numbers is

    // straightforward hardware.

    //

    // Gray coding is used only for crossing the clock boundary.

    // ========================================================================

    always_comb begin                                         // Compute next write pointer and corresponding Gray code.

        wr_ptr_bin_next = wr_ptr_bin;                         // Default behavior is to hold current write pointer.

        if (write_fire) begin                                 // Advance write pointer only when a write is actually accepted.

            wr_ptr_bin_next = wr_ptr_bin + 1'b1;              // Move to the next logical write position using natural binary wraparound.

        end                                                  // End successful-write pointer increment.

        wr_ptr_gray_next =                                   // Calculate Gray-coded version of the predicted binary pointer.

            (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;         // Standard binary-to-Gray conversion: gray = binary XOR (binary >> 1).

    end                                                      // End write-pointer next-state calculation.

    // ========================================================================

    // READ-domain next-pointer calculation

    // ========================================================================

    always_comb begin                                         // Compute next read pointer and corresponding Gray code.

        rd_ptr_bin_next = rd_ptr_bin;                         // Default behavior is to hold current read pointer.

        if (read_fire) begin                                  // Advance read pointer only when the consumer actually accepts data.

            rd_ptr_bin_next = rd_ptr_bin + 1'b1;              // Move to the next logical read position using natural binary wraparound.

        end                                                  // End successful-read pointer increment.

        rd_ptr_gray_next =                                   // Calculate Gray-coded version of predicted binary read pointer.

            (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;         // Apply the same standard binary-to-Gray conversion.

    end                                                      // End read-pointer next-state calculation.

    // ========================================================================

    // READ pointer CDC synchronizer: rd_clk -> wr_clk

    // ========================================================================

    always_ff @(posedge wr_clk) begin                         // Synchronizer state changes only on write-clock rising edges.

        if (!wr_rst_n) begin                                  // Reset write-domain copy of the remote read pointer.

            rd_ptr_gray_sync1 <= '0;                          // Force first synchronizer stage to the reset pointer value.

            rd_ptr_gray_sync2 <= '0;                          // Force second synchronizer stage to the reset pointer value.

        end else begin                                       // Normal synchronization behavior.

            rd_ptr_gray_sync1 <= rd_ptr_gray;                 // Sample asynchronous Gray-coded read pointer into first stage.

            rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;           // Pass first-stage result into second stage after one additional wr_clk period.

        end                                                  // End synchronizer normal-operation branch.

    end                                                      // End read-pointer-to-write-domain synchronizer.

    // ========================================================================

    // WRITE pointer CDC synchronizer: wr_clk -> rd_clk

    // ========================================================================

    always_ff @(posedge rd_clk) begin                         // Synchronizer state changes only on read-clock rising edges.

        if (!rd_rst_n) begin                                  // Reset read-domain copy of the remote write pointer.

            wr_ptr_gray_sync1 <= '0;                          // Force first synchronizer stage to reset pointer value.

            wr_ptr_gray_sync2 <= '0;                          // Force second synchronizer stage to reset pointer value.

        end else begin                                       // Normal synchronization behavior.

            wr_ptr_gray_sync1 <= wr_ptr_gray;                 // Sample asynchronous Gray-coded write pointer into first stage.

            wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;           // Pass first-stage sample into second stage after another rd_clk cycle.

        end                                                  // End synchronizer normal-operation branch.

    end                                                      // End write-pointer-to-read-domain synchronizer.

    // ========================================================================

    // WRITE-domain FULL detection

    // ========================================================================

    //

    // This is the subtle part of the asynchronous FIFO.

    //

    // Empty occurs when the logical pointers are equal.

    //

    // Full occurs when the write pointer has advanced exactly one complete FIFO

    // depth ahead of the read pointer.

    //

    // In Gray representation, for the standard power-of-two FIFO pointer

    // construction, that condition is detected by:

    //

    //      1. taking the synchronized read Gray pointer,

    //      2. inverting its two most-significant bits,

    //      3. keeping every remaining lower bit unchanged,

    //      4. comparing that transformed value against the NEXT write Gray

    //         pointer.

    //

    // The NEXT pointer is used because full must describe whether accepting

    // this cycle's write leaves the FIFO in the full state.

    // ========================================================================

    always_comb begin                                         // Continuously determine predicted write-domain full status.

        full_next =                                           // FIFO will be full when the next Gray write pointer reaches the full-condition encoding.

            wr_ptr_gray_next ==                               // Compare predicted local Gray write pointer against transformed remote read pointer.

            {                                                // Construct the Gray-code representation corresponding to one FIFO-depth separation.

                ~rd_ptr_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],  // Invert the two most-significant synchronized read-pointer Gray bits.

                 rd_ptr_gray_sync2[PTR_WIDTH-3:0]             // Preserve all remaining synchronized read-pointer Gray bits.

            };                                               // End transformed synchronized read-pointer concatenation.

    end                                                      // End write-domain full-detection logic.

    // ========================================================================

    // READ-domain EMPTY detection

    // ========================================================================

    //

    // The FIFO is empty from the read domain's point of view when:

    //

    //      next read Gray pointer == synchronized write Gray pointer

    //

    // Because the synchronized write pointer is intentionally delayed, the read

    // domain may conservatively remain empty for a small number of rd_clk

    // cycles after a write occurs.

    //

    // That latency is expected and safe.

    // ========================================================================

    always_comb begin                                         // Continuously determine predicted read-domain empty status.

        empty_next =                                          // Calculate the empty state resulting from the next read pointer.

            rd_ptr_gray_next == wr_ptr_gray_sync2;            // Empty when local next read position catches synchronized remote write position.

    end                                                      // End read-domain empty-detection logic.

    // ========================================================================

    // FIFO memory WRITE port

    // ========================================================================

    //

    // Memory contents are modified ONLY in the write clock domain.

    // ========================================================================

    always_ff @(posedge wr_clk) begin                         // Perform memory writes only on write-clock rising edges.

        if (write_fire) begin                                 // Store data only when the write handshake succeeds.

            mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= in_data;       // Write incoming payload into physical location selected by current write address.

        end                                                  // End accepted-write storage operation.

    end                                                      // End FIFO memory write process.

    // ========================================================================

    // WRITE-domain pointer and FULL state registers

    // ========================================================================

    always_ff @(posedge wr_clk) begin                         // Update write-side control state exclusively in wr_clk domain.

        if (!wr_rst_n) begin                                  // Apply synchronous write-domain reset.

            wr_ptr_bin <= '0;                                 // Reset binary write pointer to logical position zero.

            wr_ptr_gray <= '0;                                // Reset exported Gray write pointer to matching zero state.

            full <= 1'b0;                                     // A correctly reset FIFO begins not-full.

        end else begin                                       // Normal write-domain state evolution.

            wr_ptr_bin <= wr_ptr_bin_next;                    // Commit calculated binary write pointer.

            wr_ptr_gray <= wr_ptr_gray_next;                  // Commit Gray-coded pointer corresponding to same logical write state.

            full <= full_next;                                // Register write-domain full prediction for use during next wr_clk cycle.

        end                                                  // End write-domain normal-operation branch.

    end                                                      // End write-domain state process.

    // ========================================================================

    // READ-domain pointer and EMPTY state registers

    // ========================================================================

    always_ff @(posedge rd_clk) begin                         // Update read-side control state exclusively in rd_clk domain.

        if (!rd_rst_n) begin                                  // Apply synchronous read-domain reset.

            rd_ptr_bin <= '0;                                 // Reset binary read pointer to logical position zero.

            rd_ptr_gray <= '0;                                // Reset exported Gray read pointer to matching zero state.

            empty <= 1'b1;                                    // A correctly reset FIFO begins empty.

        end else begin                                       // Normal read-domain state evolution.

            rd_ptr_bin <= rd_ptr_bin_next;                    // Commit calculated binary read pointer.

            rd_ptr_gray <= rd_ptr_gray_next;                  // Commit Gray-coded read pointer corresponding to same logical position.

            empty <= empty_next;                              // Register read-domain empty prediction for the following rd_clk cycle.

        end                                                  // End read-domain normal-operation branch.

    end                                                      // End read-domain state process.

endmodule                                                     // End asynchronous FIFO module definition.

`default_nettype wire                                         // Restore normal implicit-net behavior for any source files compiled after this module.
