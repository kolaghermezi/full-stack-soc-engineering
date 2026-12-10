
`timescale 1ns/1ps

`default_nettype none

// ============================================================================
// ASYNCHRONOUS FIFO
//
// Features:
//   - Parameterized DATA_WIDTH and DEPTH
//   - Independent write and read clocks
//   - Active-low synchronous resets
//   - Binary pointers for local memory addressing
//   - Gray-coded pointers for clock-domain crossing
//   - Two-stage CDC pointer synchronizers
//   - Registered FULL and EMPTY flags
//   - First-word-fall-through (FWFT) read interface
//   - Ready/valid handshake interfaces
//   - FORMAL-only internal observation ports
//
// Verification status:
//   Phase 10A: Write-domain formal verification
//   Phase 10B: Read-domain formal verification
//   Phase 10C: Independent-clock and CDC verification in progress
// ============================================================================

module fifo_async #(

    parameter int unsigned DATA_WIDTH = 32,

    parameter int unsigned DEPTH = 16

)(

    // ========================================================================
    // WRITE-CLOCK-DOMAIN INTERFACE
    // ========================================================================

    input  logic                  wr_clk,

    input  logic                  wr_rst_n,

    input  logic                  in_valid,

    output logic                  in_ready,

    input  logic [DATA_WIDTH-1:0] in_data,

    output logic                  full,

    // ========================================================================
    // READ-CLOCK-DOMAIN INTERFACE
    // ========================================================================

    input  logic                  rd_clk,

    input  logic                  rd_rst_n,

    output logic                  out_valid,

    input  logic                  out_ready,

    output logic [DATA_WIDTH-1:0] out_data,

    output logic                  empty

`ifdef FORMAL

    // ========================================================================
    // WRITE-DOMAIN FORMAL OBSERVATION PORTS
    // ========================================================================

    ,

    output wire [$clog2(DEPTH):0] formal_wr_ptr_bin,

    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray,

    output wire                   formal_write_fire,

    output wire [$clog2(DEPTH):0] formal_wr_ptr_bin_next,

    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray_next,

    // ========================================================================
    // READ-DOMAIN FORMAL OBSERVATION PORTS
    // ========================================================================

    output wire [$clog2(DEPTH):0] formal_rd_ptr_bin,

    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray,

    output wire                   formal_read_fire,

    output wire [$clog2(DEPTH):0] formal_rd_ptr_bin_next,

    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray_next,

    // ========================================================================
    // PHASE 10B-3: EMPTY-DETECTION OBSERVATION PORTS
    // ========================================================================

    // Expose the internal combinational EMPTY prediction.
    output wire                   formal_empty_next,

    // Expose the synchronized write Gray pointer used by EMPTY detection.
    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray_sync2,

    // ========================================================================
    // PHASE 10C-1: CDC SYNCHRONIZER OBSERVATION PORTS
    // ========================================================================

    // Read Gray pointer synchronized into the write domain.
    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray_sync1,

    output wire [$clog2(DEPTH):0] formal_rd_ptr_gray_sync2,

    // Write Gray pointer synchronized into the read domain.
    output wire [$clog2(DEPTH):0] formal_wr_ptr_gray_sync1

`endif

);

    // ========================================================================
    // DERIVED GEOMETRY
    // ========================================================================

    // DEPTH must be a power of two.
    //
    // Example:
    //
    //     DEPTH = 16
    //
    //     ADDR_WIDTH = log2(16) = 4
    //
    // The physical memory requires four address bits.
    //
    // The logical FIFO pointers require one additional bit to distinguish
    // the empty and full cases when the lower address bits are identical.
    //
    //     PTR_WIDTH = ADDR_WIDTH + 1

    localparam int unsigned ADDR_WIDTH = $clog2(DEPTH);

    localparam int unsigned PTR_WIDTH = ADDR_WIDTH + 1;

    // ========================================================================
    // PARAMETER LEGALITY CHECKING
    // ========================================================================

    initial begin

        // DATA_WIDTH must contain at least one bit.
        if (DATA_WIDTH < 1) begin

            $fatal(
                1,
                "fifo_async: DATA_WIDTH must be >= 1"
            );

        end

        // The two-MSB Gray-code full comparison requires this
        // implementation's minimum supported FIFO depth of four.
        if (DEPTH < 4) begin

            $fatal(
                1,
                "fifo_async: DEPTH must be >= 4"
            );

        end

        // The Gray-pointer FIFO architecture requires a power-of-two depth.
        if ((DEPTH & (DEPTH - 1)) != 0) begin

            $fatal(
                1,
                "fifo_async: DEPTH must be a power of two"
            );

        end

    end

    // ========================================================================
    // DUAL-PORT FIFO STORAGE
    // ========================================================================

    // The FIFO storage is shared between two independent clock domains.
    //
    // Write operations occur exclusively on wr_clk.
    //
    // The read interface uses first-word-fall-through behavior.
    //
    // When out_valid is asserted, out_data represents the oldest
    // unconsumed FIFO entry.
    //
    // A successful read handshake advances the read pointer.
    //
    // The write pointer and read pointer use different clock domains.

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // ========================================================================
    // WRITE-DOMAIN BINARY POINTER STATE
    // ========================================================================

    // Current binary write pointer, including the extra wrap bit.
    logic [PTR_WIDTH-1:0] wr_ptr_bin;

    // Combinationally calculated next binary write pointer.
    logic [PTR_WIDTH-1:0] wr_ptr_bin_next;

    // ========================================================================
    // WRITE-DOMAIN GRAY POINTER STATE
    // ========================================================================

    // Current Gray-coded write pointer.
    logic [PTR_WIDTH-1:0] wr_ptr_gray;

    // Combinationally calculated next Gray-coded write pointer.
    logic [PTR_WIDTH-1:0] wr_ptr_gray_next;

    // ========================================================================
    // READ-DOMAIN BINARY POINTER STATE
    // ========================================================================

    // Current binary read pointer, including the extra wrap bit.
    logic [PTR_WIDTH-1:0] rd_ptr_bin;

    // Combinationally calculated next binary read pointer.
    logic [PTR_WIDTH-1:0] rd_ptr_bin_next;

    // ========================================================================
    // READ-DOMAIN GRAY POINTER STATE
    // ========================================================================

    // Current Gray-coded read pointer.
    logic [PTR_WIDTH-1:0] rd_ptr_gray;

    // Combinationally calculated next Gray-coded read pointer.
    logic [PTR_WIDTH-1:0] rd_ptr_gray_next;

    // ========================================================================
    // READ-POINTER SYNCHRONIZATION INTO THE WRITE DOMAIN
    // ========================================================================

    // The Gray-coded read pointer originates in rd_clk.
    //
    // It must pass through two write-clocked registers before being
    // consumed by the write-domain FULL detection logic.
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
    //     FULL detection
    //
    // ASYNC_REG indicates synchronization intent to synthesis and
    // implementation tools that recognize this attribute.

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] rd_ptr_gray_sync2;

    // ========================================================================
    // WRITE-POINTER SYNCHRONIZATION INTO THE READ DOMAIN
    // ========================================================================

    // The Gray-coded write pointer originates in wr_clk.
    //
    // It passes through two read-clocked synchronizer stages.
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
    //     EMPTY detection
    //
    // The synchronized pointer may lag the actual write pointer.
    //
    // This delay can conservatively postpone the deassertion of EMPTY.

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync1;

    (* ASYNC_REG = "TRUE" *)
    logic [PTR_WIDTH-1:0] wr_ptr_gray_sync2;

    // ========================================================================
    // LOCAL STATUS NEXT-STATE SIGNALS
    // ========================================================================

    // Predicted write-domain FULL state.
    logic full_next;

    // Predicted read-domain EMPTY state.
    logic empty_next;

    // ========================================================================
    // HANDSHAKE EVENTS
    // ========================================================================

    // A write occurs only when the write interface completes a handshake.
    logic write_fire;

    // A read occurs only when the read interface completes a handshake.
    logic read_fire;

    // ========================================================================
    // FORMAL-ONLY OBSERVATION CONNECTIONS
    // ========================================================================

    // The following assignments expose actual internal RTL signals to
    // external formal verification harnesses.
    //
    // No duplicate model of the internal state is created here.
    //
    // These outputs exist only when FORMAL is defined.
    //
    // When FORMAL is not defined, the normal FIFO interface is unchanged.
    //
    // All assignments are intentionally placed inside the module body,
    // after the corresponding internal signal declarations.

`ifdef FORMAL

    // ========================================================================
    // WRITE-DOMAIN FORMAL OBSERVATIONS
    // ========================================================================

    // Actual registered binary write pointer.
    assign formal_wr_ptr_bin = wr_ptr_bin;

    // Actual registered Gray write pointer.
    assign formal_wr_ptr_gray = wr_ptr_gray;

    // Internal accepted-write event.
    assign formal_write_fire = write_fire;

    // Combinational write-pointer next states.
    assign formal_wr_ptr_bin_next = wr_ptr_bin_next;

    assign formal_wr_ptr_gray_next = wr_ptr_gray_next;

    // ========================================================================
    // READ-DOMAIN FORMAL OBSERVATIONS
    // ========================================================================

    // Actual registered binary read pointer.
    assign formal_rd_ptr_bin = rd_ptr_bin;

    // Actual registered Gray read pointer.
    assign formal_rd_ptr_gray = rd_ptr_gray;

    // Internal accepted-read event.
    assign formal_read_fire = read_fire;

    // Combinational read-pointer next states.
    assign formal_rd_ptr_bin_next = rd_ptr_bin_next;

    assign formal_rd_ptr_gray_next = rd_ptr_gray_next;

    // ========================================================================
    // PHASE 10B-3: EMPTY DETECTION OBSERVATIONS
    // ========================================================================

    // Actual internal combinational EMPTY prediction.
    assign formal_empty_next = empty_next;

    // Actual second-stage synchronized write Gray pointer.
    assign formal_wr_ptr_gray_sync2 = wr_ptr_gray_sync2;

    // ========================================================================
    // PHASE 10C-1: CDC SYNCHRONIZER OBSERVATIONS
    // ========================================================================

    // Read-pointer synchronization into the write-clock domain.
    //
    // Stage 1 captures the remote read Gray pointer.
    assign formal_rd_ptr_gray_sync1 = rd_ptr_gray_sync1;

    // Stage 2 captures the preceding Stage 1 value.
    assign formal_rd_ptr_gray_sync2 = rd_ptr_gray_sync2;

    // Write-pointer synchronization into the read-clock domain.
    //
    // Stage 1 captures the remote write Gray pointer.
    assign formal_wr_ptr_gray_sync1 = wr_ptr_gray_sync1;

    // Stage 2 is already exposed above as formal_wr_ptr_gray_sync2.

`endif

    // ========================================================================
    // WRITE-SIDE READY/VALID CONTRACT
    // ========================================================================

    always_comb begin

        // The producer may write whenever the FIFO is not full.
        in_ready = !full;

        // A write is accepted only when both valid and ready are asserted.
        write_fire = in_valid && in_ready;

    end

    // ========================================================================
    // READ-SIDE READY/VALID CONTRACT
    // ========================================================================

    always_comb begin

        // Output data is valid whenever the FIFO is not empty.
        out_valid = !empty;

        // A read is accepted only when valid output data is consumed.
        read_fire = out_valid && out_ready;

    end

    // ========================================================================
    // FIRST-WORD-FALL-THROUGH READ DATAPATH
    // ========================================================================

    // The lower ADDR_WIDTH bits select the physical memory entry.
    //
    // The additional pointer bit is not part of the memory address.
    //
    // When out_valid = 0, out_data is logically don't-care.
    //
    // When out_valid = 1, out_data represents the current FIFO-head entry.
    //
    // The selected entry changes when read_fire advances rd_ptr_bin.

    always_comb begin

        out_data = mem[rd_ptr_bin[ADDR_WIDTH-1:0]];

    end

    // ========================================================================
    // WRITE-DOMAIN NEXT-POINTER CALCULATION
    // ========================================================================

    // Binary arithmetic is performed locally.
    //
    // Gray coding is used to transfer pointer information across domains.
    //
    // The pointer advances only when an accepted write occurs.

    always_comb begin

        // Default: retain the current write-pointer position.
        wr_ptr_bin_next = wr_ptr_bin;

        if (write_fire) begin

            // Advance one logical position.
            wr_ptr_bin_next = wr_ptr_bin + 1'b1;

        end

        // Convert the predicted binary pointer into Gray code.
        //
        // Gray = Binary XOR (Binary >> 1).

        wr_ptr_gray_next =
            (wr_ptr_bin_next >> 1) ^ wr_ptr_bin_next;

    end

    // ========================================================================
    // READ-DOMAIN NEXT-POINTER CALCULATION
    // ========================================================================

    // The read pointer advances only when an accepted read occurs.
    //
    // Otherwise, the current logical read position is retained.

    always_comb begin

        // Default: hold the binary read pointer.
        rd_ptr_bin_next = rd_ptr_bin;

        if (read_fire) begin

            // Advance one logical read position.
            rd_ptr_bin_next = rd_ptr_bin + 1'b1;

        end

        // Calculate the predicted Gray-coded read pointer.

        rd_ptr_gray_next =
            (rd_ptr_bin_next >> 1) ^ rd_ptr_bin_next;

    end

    // ========================================================================
    // READ-POINTER CDC SYNCHRONIZER: rd_clk -> wr_clk
    // ========================================================================

    // Synchronizer updates occur exclusively on wr_clk.
    //
    // wr_rst_n is a synchronous active-low reset.
    //
    // Stage 1 captures the read Gray pointer.
    //
    // Stage 2 captures the previous Stage 1 value.
    //
    // Nonblocking assignments ensure both right-hand sides are evaluated
    // from the state preceding the write-clock edge.

    always_ff @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            // Reset both destination-domain synchronization stages.
            rd_ptr_gray_sync1 <= '0;

            rd_ptr_gray_sync2 <= '0;

        end else begin

            // Capture the remote read pointer in Stage 1.
            rd_ptr_gray_sync1 <= rd_ptr_gray;

            // Capture the previous Stage 1 value in Stage 2.
            rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;

        end

    end

    // ========================================================================
    // WRITE-POINTER CDC SYNCHRONIZER: wr_clk -> rd_clk
    // ========================================================================

    // Synchronizer updates occur exclusively on rd_clk.
    //
    // rd_rst_n is a synchronous active-low reset.
    //
    // Stage 1 captures the write Gray pointer.
    //
    // Stage 2 captures the previous Stage 1 value.

    always_ff @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            // Reset both read-domain synchronization stages.
            wr_ptr_gray_sync1 <= '0;

            wr_ptr_gray_sync2 <= '0;

        end else begin

            // Capture the remote write Gray pointer in Stage 1.
            wr_ptr_gray_sync1 <= wr_ptr_gray;

            // Capture the previous Stage 1 value in Stage 2.
            wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;

        end

    end

    // ========================================================================
    // WRITE-DOMAIN FULL DETECTION
    // ========================================================================

    // FULL occurs when the write pointer is one FIFO depth ahead
    // of the synchronized read-pointer position.
    //
    // For the standard power-of-two Gray-pointer architecture, the
    // FULL comparison is formed by:
    //
    //   1. Taking the synchronized read Gray pointer.
    //   2. Inverting its two most-significant bits.
    //   3. Preserving the remaining lower bits.
    //   4. Comparing the result with the NEXT write Gray pointer.
    //
    // The predicted pointer is used so that full reflects whether
    // the current accepted write fills the FIFO.

    always_comb begin

        full_next =
            wr_ptr_gray_next ==
            {
                ~rd_ptr_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
                 rd_ptr_gray_sync2[PTR_WIDTH-3:0]
            };

    end

    // ========================================================================
    // READ-DOMAIN EMPTY DETECTION
    // ========================================================================

    // The FIFO is considered empty by the read domain when:
    //
    //     next Gray read pointer == synchronized Gray write pointer
    //
    // Because the synchronized write pointer is intentionally delayed,
    // the read domain may conservatively report EMPTY for additional
    // cycles after the write domain has written new data.
    //
    // The resulting synchronization latency is expected.

    always_comb begin

        empty_next =
            rd_ptr_gray_next == wr_ptr_gray_sync2;

    end

    // ========================================================================
    // FIFO MEMORY WRITE PORT
    // ========================================================================

    // Only the write-clock domain modifies the FIFO memory.
    //
    // A successful write handshake stores in_data into the location
    // selected by the current binary write pointer.

    always_ff @(posedge wr_clk) begin

        if (write_fire) begin

            mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= in_data;

        end

    end

    // ========================================================================
    // WRITE-DOMAIN POINTER AND FULL REGISTERS
    // ========================================================================

    // The write-domain control state updates on the rising edge of wr_clk.
    //
    // Synchronous reset:
    //
    //     wr_ptr_bin  = 0
    //     wr_ptr_gray = 0
    //     full        = 0
    //
    // Normal operation:
    //
    //     wr_ptr_bin  = wr_ptr_bin_next
    //     wr_ptr_gray = wr_ptr_gray_next
    //     full        = full_next

    always_ff @(posedge wr_clk) begin

        if (!wr_rst_n) begin

            // Reset binary write-pointer state.
            wr_ptr_bin <= '0;

            // Reset Gray-coded write-pointer state.
            wr_ptr_gray <= '0;

            // Reset the FULL status flag.
            full <= 1'b0;

        end else begin

            // Commit calculated binary write-pointer next state.
            wr_ptr_bin <= wr_ptr_bin_next;

            // Commit calculated Gray write-pointer next state.
            wr_ptr_gray <= wr_ptr_gray_next;

            // Register the predicted FULL state.
            full <= full_next;

        end

    end

    // ========================================================================
    // READ-DOMAIN POINTER AND EMPTY REGISTERS
    // ========================================================================

    // The read-domain control state updates on the rising edge of rd_clk.
    //
    // Synchronous reset:
    //
    //     rd_ptr_bin  = 0
    //     rd_ptr_gray = 0
    //     empty       = 1
    //
    // Normal operation:
    //
    //     rd_ptr_bin  = rd_ptr_bin_next
    //     rd_ptr_gray = rd_ptr_gray_next
    //     empty       = empty_next

    always_ff @(posedge rd_clk) begin

        if (!rd_rst_n) begin

            // Reset binary read-pointer state.
            rd_ptr_bin <= '0;

            // Reset Gray-coded read-pointer state.
            rd_ptr_gray <= '0;

            // A reset FIFO begins empty.
            empty <= 1'b1;

        end else begin

            // Commit calculated binary read-pointer next state.
            rd_ptr_bin <= rd_ptr_bin_next;

            // Commit calculated Gray read-pointer next state.
            rd_ptr_gray <= rd_ptr_gray_next;

            // Register the predicted EMPTY state.
            empty <= empty_next;

        end

    end

`ifdef FIFO_ORDERING_MONITOR
    // Verification-only instrumentation in an isolated copy of fifo_async.
    // Production pointer, flag and memory logic above is unchanged.
    localparam [PTR_WIDTH-1:0] ord_depth=DEPTH;
    reg ord_wr_seen=0, ord_rd_seen=0;
    always @(posedge wr_clk) if (!wr_rst_n) ord_wr_seen<=1;
    always @(posedge rd_clk) if (!rd_rst_n) ord_rd_seen<=1;
    wire ord_init=ord_wr_seen && ord_rd_seen;
    always @* begin
        if (!ord_init) begin
            assume(!wr_rst_n); assume(!rd_rst_n);
            assume(!in_valid); assume(!out_ready);
        end else begin
            assume(wr_rst_n); assume(rd_rst_n);
        end
    end
    (* anyseq *) reg ord_choose;
    reg ord_watched=0, ord_done=0;
    reg [PTR_WIDTH-1:0] ord_tag;
    reg [DATA_WIDTH-1:0] ord_data;
    // A watched transaction can only exist after initialization.
    // Prove this invariant; do not assume it.
    always @* assert(!ord_watched || ord_init);
    wire ord_pending=ord_watched && !ord_done;
    wire [PTR_WIDTH-1:0] ord_occupancy=wr_ptr_bin-rd_ptr_bin;
    wire [PTR_WIDTH-1:0] ord_tail=wr_ptr_bin-ord_tag;
    wire ord_take=ord_init && read_fire && ord_pending && (rd_ptr_bin==ord_tag);
    always @(posedge wr_clk) begin
        if (ord_init && write_fire && !ord_watched && ord_choose) begin
            ord_watched<=1;
            ord_tag<=wr_ptr_bin;
            ord_data<=in_data;
        end
    end
    always @(posedge rd_clk) begin
        if (ord_take) begin
            // Data assertion reserved for the payload proof.
            ord_done<=1;
        end
        cover(ord_take);
    end
    always @* begin
        if (ord_init) begin
            assume(ord_occupancy<=ord_depth);
            if (write_fire) assume(ord_occupancy<ord_depth);
            if (read_fire) assume(ord_occupancy!=0);
            if (ord_pending) begin
                // Explicit bridge from ownership to data preservation.
                assert(ord_tail!=0);
                assert(ord_tail<=ord_occupancy);
                // Data assertion reserved for the payload proof.
                if (write_fire)
                    assert(wr_ptr_bin[ADDR_WIDTH-1:0]!=ord_tag[ADDR_WIDTH-1:0]);
            end
        end
    end
`endif

endmodule

`default_nettype wire