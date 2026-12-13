
`timescale 1ns/1ps
`default_nettype none

module fifo_async #(
    parameter int unsigned DATA_WIDTH = 32,
    parameter int unsigned DEPTH      = 16
)(
    // ========================================================================
    // Write-clock-domain interface
    // ========================================================================

    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  in_valid,
    output logic                  in_ready,
    input  logic [DATA_WIDTH-1:0] in_data,
    output logic                  full,

    // ========================================================================
    // Read-clock-domain interface
    // ========================================================================

    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    output logic                  out_valid,
    input  logic                  out_ready,
    output logic [DATA_WIDTH-1:0] out_data,
    output logic                  empty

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
    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray_next,

    // ========================================================================
    // Phase 10B-3: EMPTY detection formal observation ports
    // ========================================================================

    // Expose the actual combinational empty-state prediction.
    output wire                   formal_empty_next,

    // Expose the second-stage synchronized write Gray pointer.
    // This is the write-pointer value consumed by read-domain empty detection.
    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray_sync2

`endif

);

    // ========================================================================
    // Derived geometry
    // ========================================================================

    // DEPTH is intentionally constrained to a power of two.
    //
    // Example:
    //     DEPTH = 16
    //     ADDR_WIDTH = log2(16) = 4
    //
    // Four bits select one of sixteen physical storage entries.
    //
    // The logical FIFO pointer requires one additional wrap/history bit.
    //
    //     PTR_WIDTH = ADDR_WIDTH + 1
    //
    // This extra bit distinguishes a pointer match caused by an empty FIFO
    // from the address wraparound associated with a full FIFO.

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);

    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1;

    // ========================================================================
    // Parameter legality checking
    // ========================================================================

    initial begin

        if (DATA_WIDTH < 1) begin

            $fatal(
                1,
                "fifo_async: DATA_WIDTH must be >= 1"
            );

        end

        if (DEPTH < 4) begin

            $fatal(
                1,
                "fifo_async: DEPTH must be >= 4"
            );

        end

        if ((DEPTH & (DEPTH - 1)) != 0) begin

            $fatal(
                1,
                "fifo_async: DEPTH must be a power of two"
            );

        end

    end

    // ========================================================================
    // Dual-port FIFO storage
    // ========================================================================

    // The FIFO memory is shared between two independent clock domains.
    //
    // WRITE:
    //     A successful write handshake stores one incoming data element
    //     into the entry selected by the binary write pointer.
    //
    // READ:
    //     The read interface uses first-word-fall-through behavior.
    //
    //     When out_valid is asserted, out_data represents the current
    //     FIFO-head entry.
    //
    //     The read pointer advances only when out_valid and out_ready
    //     are both asserted at a read-clock edge.
    //
    // Only the write-clock domain modifies the memory contents.

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // ========================================================================
    // Write-domain binary pointer state
    // ========================================================================

    logic [PTR_WIDTH-1:0] wr_ptr_bin;

    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;

    // ========================================================================
    // Write-domain Gray pointer state
    // ========================================================================

    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;

    // ========================================================================
    // Read-domain binary pointer state
    // ========================================================================

    logic [PTR_WIDTH-1:0] rd_ptr_bin;

    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;

    // ========================================================================
    // Read-domain Gray pointer state
    // ========================================================================

    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;

    // ========================================================================
    // Read-pointer synchronization into the WRITE domain
    // ========================================================================

    // The read Gray pointer originates in the rd_clk domain.
    //
    // It must pass through two write-clocked registers before being
    // consumed by write-domain full-detection logic.
    //
    //     rd_ptr_gray
    //          |
    //          v
    //     rd_ptr_gray_sync1
    //          |
    //          v
    //     rd_ptr_gray_sync2
    //          |
    //          v
    //     WRITE-domain full detection
    //
    // ASYNC_REG attributes communicate synchronizer intent to supported
    // synthesis and physical-design tools.

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync2;

    // ========================================================================
    // Write-pointer synchronization into the READ domain
    // ========================================================================

    // The write Gray pointer originates in the wr_clk domain.
    //
    // It passes through two read-clocked synchronization stages.
    //
    //     wr_ptr_gray
    //          |
    //          v
    //     wr_ptr_gray_sync1
    //          |
    //          v
    //     wr_ptr_gray_sync2
    //          |
    //          v
    //     READ-domain empty detection
    //
    // The synchronized value may lag behind the actual write pointer.
    // This delay is intentional and can conservatively delay the
    // deassertion of EMPTY after a write.

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync2;

    // ========================================================================
    // Local status next-state signals
    // ========================================================================

    // Predicted full condition after the next write-pointer update.
    logic full_next;

    // Predicted empty condition after the next read-pointer update.
    logic empty_next;

    // ========================================================================
    // Handshake events
    // ========================================================================

    // A write is accepted only when in_valid and in_ready are asserted.
    logic write_fire;

    // A read is accepted only when out_valid and out_ready are asserted.
    logic read_fire;

    // ========================================================================
    // FORMAL-only observation connections
    // ========================================================================

    // These connections expose internal DUT signals to external formal
    // verification harnesses without requiring hierarchical references.
    //
    // They are available only when FORMAL is defined.
    //
    // Normal simulation and synthesis retain the original FIFO interface.
    //
    // The assignments below expose implementation signals directly.
    // They do not calculate substitute pointer values or modify DUT state.

`ifdef FORMAL

    // ========================================================================
    // Write-domain formal observation assignments
    // ========================================================================

    // Actual registered binary write pointer.
    assign formal_wr_ptr_bin = wr_ptr_bin;

    // Actual registered Gray-coded write pointer.
    assign formal_wr_ptr_gray = wr_ptr_gray;

    // Actual accepted-write event.
    assign formal_write_fire = write_fire;

    // Actual combinational binary write-pointer next state.
    assign formal_wr_ptr_bin_next = wr_ptr_bin_next;

    // Actual combinational Gray write-pointer next state.
    assign formal_wr_ptr_gray_next = wr_ptr_gray_next;

    // ========================================================================
    // Read-domain formal observation assignments
    // ========================================================================

    // Actual registered binary read pointer.
    assign formal_rd_ptr_bin = rd_ptr_bin;

    // Actual registered Gray-coded read pointer.
    assign formal_rd_ptr_gray = rd_ptr_gray;

    // Actual accepted-read event.
    assign formal_read_fire = read_fire;

    // Actual combinational binary read-pointer next state.
    assign formal_rd_ptr_bin_next = rd_ptr_bin_next;

    // Actual combinational Gray read-pointer next state.
    assign formal_rd_ptr_gray_next = rd_ptr_gray_next;

    // ========================================================================
    // Phase 10B-3: EMPTY detection formal observation assignments
    // ========================================================================

    // Observe the actual combinational empty-state prediction.
    //
    // The formal harness will independently calculate whether the
    // predicted Gray read pointer matches the synchronized Gray write
    // pointer and compare that result against this signal.
    assign formal_empty_next = empty_next;

    // Observe the actual second-stage synchronized write pointer.
    //
    // This is the pointer copy that read-domain EMPTY detection uses.
    //
    // The formal harness must observe the real second-stage register,
    // not the unsynchronized write pointer.
    assign formal_wr_ptr_gray_sync2 = wr_ptr_gray_sync2;

`endif

    // ========================================================================
    // Write-side ready/valid contract
    // ========================================================================

    always_comb begin

        // The producer may write whenever the FIFO is not full.
        in_ready = !full;

        // A write operation occurs only on an accepted handshake.
        write_fire = in_valid && in_ready;

    end

    // ========================================================================
    // Read-side ready/valid contract
    // ========================================================================

    always_comb begin

        // Output data is valid whenever the read domain is not empty.
        out_valid = !empty;

        // A read occurs only when valid data is accepted by the consumer.
        read_fire = out_valid && out_ready;

    end

    // ========================================================================
    // First-word-fall-through / show-ahead read datapath
    // ========================================================================

    // Only the lower ADDR_WIDTH pointer bits select a RAM entry.
    //
    // The additional wrap bit is not part of the RAM address.
    //
    // When out_valid = 0:
    //     out_data is logically don't-care.
    //
    // When out_valid = 1:
    //     out_data represents the current FIFO-head entry.
    //
    // The head entry remains selected until a successful read handshake
    // advances the binary read pointer.

    always_comb begin

        out_data = mem[rd_ptr_bin[ADDR_WIDTH-1:0]];

    end

    // ========================================================================
    // WRITE-domain next-pointer calculation
    // ========================================================================

    // Binary arithmetic is used locally for pointer incrementing.
    //
    // The corresponding Gray encoding is generated for clock-domain
    // crossing and full-detection logic.

    always_comb begin

        // Hold the current binary pointer by default.
        wr_ptr_bin_next = wr_ptr_bin;

        // Advance only when a write has been accepted.
        if (write_fire) begin

            wr_ptr_bin_next = wr_ptr_bin + 1'b1;

        end

        // Convert the predicted binary pointer into Gray code.
        wr_ptr_gray_next =
            (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;

    end

    // ========================================================================
    // READ-domain next-pointer calculation
    // ========================================================================

    // The read pointer advances only when the current FIFO-head
    // data element is successfully consumed.
    //
    // Otherwise, both the binary and Gray next-state values correspond
    // to the current logical read position.

    always_comb begin

        // Hold the current binary read pointer by default.
        rd_ptr_bin_next = rd_ptr_bin;

        // Increment the pointer after an accepted read handshake.
        if (read_fire) begin

            rd_ptr_bin_next = rd_ptr_bin + 1'b1;

        end

        // Convert the predicted binary read pointer into Gray code.
        rd_ptr_gray_next =
            (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;

    end

    // ========================================================================
    // READ pointer CDC synchronizer: rd_clk -> wr_clk
    // ========================================================================

    // The two-stage read-pointer synchronizer operates in the WRITE domain.
    //
    // Both stages use synchronous active-low write-domain reset.
    //
    // The first stage captures the remote read Gray pointer.
    // The second stage captures the preceding first-stage value.

    always_ff @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            rd_ptr_gray_sync1 <= '0;

            rd_ptr_gray_sync2 <= '0;

        end else begin

            rd_ptr_gray_sync1 <= rd_ptr_gray;

            rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;

        end

    end

    // ========================================================================
    // WRITE pointer CDC synchronizer: wr_clk -> rd_clk
    // ========================================================================

    // The two-stage write-pointer synchronizer operates in the READ domain.
    //
    // Both stages use synchronous active-low read-domain reset.
    //
    // The first stage captures the remote write Gray pointer.
    // The second stage captures the preceding first-stage value.
    //
    // The second-stage output is used by empty detection.

    always_ff @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            wr_ptr_gray_sync1 <= '0;

            wr_ptr_gray_sync2 <= '0;

        end else begin

            wr_ptr_gray_sync1 <= wr_ptr_gray;

            wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;

        end

    end

    // ========================================================================
    // WRITE-domain FULL detection
    // ========================================================================

    // Full occurs when the write pointer has advanced one complete FIFO
    // depth beyond the synchronized read-pointer position.
    //
    // For the standard power-of-two Gray-pointer FIFO architecture,
    // full detection compares the predicted write Gray pointer against
    // the synchronized read Gray pointer with its two most-significant
    // Gray bits inverted.
    //
    // The NEXT write pointer is used so the registered full flag
    // describes the result of the current accepted write.

    always_comb begin

        full_next =
            wr_ptr_gray_next ==
            {
                ~rd_ptr_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
                 rd_ptr_gray_sync2[PTR_WIDTH-3:0]
            };

    end

    // ========================================================================
    // READ-domain EMPTY detection
    // ========================================================================

    // The read domain considers the FIFO empty when the predicted Gray
    // read pointer equals the second-stage synchronized Gray write pointer.
    //
    // This comparison is intentionally performed using the synchronized
    // write-pointer copy rather than the unsynchronized write pointer.
    //
    // The synchronization delay can cause the read domain to report EMPTY
    // for additional cycles after the write domain has stored data.
    //
    // Such conservative empty reporting is expected.
    //
    // Phase 10B-3a verifies the combinational equation:
    //
    //     empty_next = (rd_ptr_gray_next == wr_ptr_gray_sync2)
    //
    // Phase 10B-3b will verify its registered transition.

    always_comb begin

        // Predict whether the FIFO will be empty after the next read update.
        empty_next =
            rd_ptr_gray_next == wr_ptr_gray_sync2;

    end

    // ========================================================================
    // FIFO memory WRITE port
    // ========================================================================

    // Only accepted write handshakes modify the FIFO storage.
    //
    // Writes occur on the rising edge of wr_clk.
    //
    // The current binary write pointer selects the storage address.

    always_ff @(posedge wr_clk) begin

        if (write_fire) begin

            mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= in_data;

        end

    end

    // ========================================================================
    // WRITE-domain pointer and FULL state registers
    // ========================================================================

    // The write pointer and full flag are updated exclusively on wr_clk.
    //
    // wr_rst_n is a synchronous active-low reset.
    //
    // When reset is asserted:
    //     binary write pointer = 0
    //     Gray write pointer   = 0
    //     full flag            = 0
    //
    // During normal operation:
    //     both pointers capture their calculated next-state values
    //     full captures the predicted full condition

    always_ff @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            wr_ptr_bin <= '0;

            wr_ptr_gray <= '0;

            full <= 1'b0;

        end else begin

            wr_ptr_bin <= wr_ptr_bin_next;

            wr_ptr_gray <= wr_ptr_gray_next;

            full <= full_next;

        end

    end

    // ========================================================================
    // READ-domain pointer and EMPTY state registers
    // ========================================================================

    // The read pointer and empty flag are updated exclusively on rd_clk.
    //
    // rd_rst_n is a synchronous active-low reset.
    //
    // When reset is asserted:
    //     binary read pointer = 0
    //     Gray read pointer   = 0
    //     empty flag          = 1
    //
    // During normal operation:
    //     both pointers capture their calculated next-state values
    //     empty captures the predicted empty condition
    //
    // The empty flag is registered so that it reflects the state after
    // the corresponding read-clock transition.

    always_ff @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            rd_ptr_bin <= '0;

            rd_ptr_gray <= '0;

            empty <= 1'b1;

        end else begin

            rd_ptr_bin <= rd_ptr_bin_next;

            rd_ptr_gray <= rd_ptr_gray_next;

            empty <= empty_next;

        end

    end

endmodule

`default_nettype wire
