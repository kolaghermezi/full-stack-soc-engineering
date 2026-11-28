`timescale 1ns/1ps

// A single arbitrary accepted write is tracked end-to-end.
// This avoids maintaining a second complete FIFO data memory.
// Instrumented DUT differs only by observation ports. Proof uses DATA_WIDTH=8, DEPTH=4.
module fifo_sync_tracked_formal;
    localparam int unsigned DATA_WIDTH = 32;
    localparam int unsigned DEPTH = 16;
    localparam int unsigned COUNT_WIDTH = $clog2(DEPTH+1);
    localparam int unsigned PTR_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    // Preserve the working project's abstract-clock convention.
    logic clk;
    initial clk = 1'b0;
    always @($global_clock) clk <= ~clk;

    (* anyseq *) logic rst_n;
    (* anyseq *) logic in_valid;
    (* anyseq *) logic [DATA_WIDTH-1:0] in_data;
    (* anyseq *) logic out_ready;

    // A nondeterministic choice of which accepted write to follow.
    // This is NOT an assumption: the solver may choose any write.
    (* anyseq *) logic select_write;

    logic in_ready, out_valid, full, empty;
    logic [DATA_WIDTH-1:0] out_data;
    logic [COUNT_WIDTH-1:0] occupancy;
    logic [PTR_WIDTH-1:0] proof_wr_ptr, proof_rd_ptr;
    logic [PTR_WIDTH-1:0] tracked_addr;
    logic [DATA_WIDTH-1:0] proof_mem_word;

    fifo_sync_instrumented #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data),
        .full(full), .empty(empty), .occupancy(occupancy),
        .proof_addr(tracked_addr), .proof_wr_ptr(proof_wr_ptr),
        .proof_rd_ptr(proof_rd_ptr), .proof_mem_word(proof_mem_word)
    );

    wire wr = in_valid && in_ready;
    wire rd = out_valid && out_ready;

    // The DUT has undefined state until a synchronous reset edge.
    initial assume(!rst_n);
    // Require reset to be sampled at the first DUT rising edge. Merely
    // assuming reset low at global time zero would not guarantee this.
    logic first_rising_edge = 1'b1;
    always @(posedge clk) begin
        if (first_rising_edge) assume(!rst_n);
        first_rising_edge <= 1'b0;
    end

    // The checker adopts one item during an accepted write. 'older' counts
    // pre-existing entries still ahead of the selected item, including the
    // simultaneous removal of the old head when wr && rd.
    logic tracked;
    logic [DATA_WIDTH-1:0] tracked_data;
    logic [COUNT_WIDTH-1:0] older;
    logic check_pending;
    logic [DATA_WIDTH-1:0] expected_data;

    // Coverage bookkeeping is checker-only; no DUT assumptions added.
    logic captured_once;
    logic delivered_once;
    logic tagged_during_simultaneous;
    logic simultaneous_delivered_once;

    // Checker state is defined before the first formal clock edge; the DUT
    // itself is initialized by the first sampled synchronous reset.
    initial begin
        tracked = 1'b0;
        tracked_data = '0;
        tracked_addr = '0;
        older = '0;
        check_pending = 1'b0;
        expected_data = '0;
        captured_once = 1'b0;
        delivered_once = 1'b0;
        tagged_during_simultaneous = 1'b0;
        simultaneous_delivered_once = 1'b0;
    end

    always @(posedge clk) begin
        // Nonblocking assignments in the DUT mean the result of a read at
        // this clock edge is checked at the NEXT rising edge. The check is
        // intentionally performed before this edge's reset/update effects.
        if (check_pending)
            assert(out_data == expected_data);

        if (!rst_n) begin
            tracked <= 1'b0;
            tracked_data <= '0;
            tracked_addr <= '0;
            older <= '0;
            check_pending <= 1'b0;
            expected_data <= '0;
            captured_once <= 1'b0;
            delivered_once <= 1'b0;
            tagged_during_simultaneous <= 1'b0;
            simultaneous_delivered_once <= 1'b0;
        end else begin
            check_pending <= 1'b0;

            assert(occupancy <= COUNT_WIDTH'(DEPTH));

            // Legal circular-buffer addresses.
            // Strengthen the k-induction hypothesis.
            assert(int'(proof_wr_ptr) < DEPTH);
            assert(int'(proof_rd_ptr) < DEPTH);

            // DEPTH=4: truncation implements modulo-four circular arithmetic.
            assert(int'(proof_wr_ptr) == ((int'(proof_rd_ptr) + int'(occupancy)) % DEPTH));

            // Required tracker invariant: a live item occupies one of the
            // FIFO's valid logical positions (0 is the oldest item).
            if (tracked) begin
                assert(occupancy > 0);
                assert(older < occupancy);
                assert(int'(tracked_addr) == ((int'(proof_rd_ptr) + int'(older)) % DEPTH));
                assert(proof_mem_word == tracked_data);
            end

            if (!tracked) begin
                if (wr && select_write) begin
                    tracked <= 1'b1;
                    tracked_data <= in_data;
                    tracked_addr <= proof_wr_ptr;
                    older <= occupancy - (rd ? 1'b1 : 1'b0);
                    captured_once <= 1'b1;
                    tagged_during_simultaneous <= rd;
                end
            end else if (rd) begin
                if (older == 0) begin
                    // The selected item is exactly the next logical read.
                    // Check its registered output on the subsequent edge.
                    tracked <= 1'b0;
                    expected_data <= tracked_data;
                    check_pending <= 1'b1;
                    delivered_once <= 1'b1;
                    if (tagged_during_simultaneous)
                        simultaneous_delivered_once <= 1'b1;
                end else begin
                    older <= older - 1'b1;
                end
            end

            // No changes to 'older' on a write-only or idle cycle.
            // Writes appended after the selected item cannot overtake it.
        end
    end

    // At least one genuine input->output witness must be reachable.
    always @(posedge clk) begin
        if (rst_n) begin
            cover(captured_once && delivered_once);
            cover(simultaneous_delivered_once);
        end
    end
endmodule
