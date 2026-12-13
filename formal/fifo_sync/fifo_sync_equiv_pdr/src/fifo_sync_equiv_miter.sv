`timescale 1ns/1ps
// Equivalence miter: production fifo_sync vs. observation-only instrumented copy.
// Formal configuration defaults to DATA_WIDTH=8, DEPTH=4.
// Functional outputs are checked; proof_* observation outputs are not functional.
// No assumptions are made about in_valid, in_data, out_ready after initial reset.
module fifo_sync_equiv_miter #(
    parameter int unsigned DATA_WIDTH = 8,
    parameter int unsigned DEPTH = 4
);
    localparam int unsigned COUNT_WIDTH = $clog2(DEPTH + 1);
    localparam int unsigned PTR_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    logic clk;
    initial clk = 1'b0;
    always @($global_clock) clk <= ~clk;

    (* anyseq *) logic rst_n;
    (* anyseq *) logic in_valid;
    (* anyseq *) logic [DATA_WIDTH-1:0] in_data;
    (* anyseq *) logic out_ready;

    // Unconstrained observation address; it cannot affect functional behavior.
    (* anyseq *) logic [PTR_WIDTH-1:0] proof_addr;

    logic p_in_ready, p_out_valid, p_full, p_empty;
    logic [DATA_WIDTH-1:0] p_out_data;
    logic [COUNT_WIDTH-1:0] p_occupancy;

    logic i_in_ready, i_out_valid, i_full, i_empty;
    logic [DATA_WIDTH-1:0] i_out_data;
    logic [COUNT_WIDTH-1:0] i_occupancy;

    logic [PTR_WIDTH-1:0] proof_wr_ptr, proof_rd_ptr;
    logic [DATA_WIDTH-1:0] proof_mem_word;

    fifo_sync #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) production (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(p_in_ready), .in_data(in_data),
        .out_valid(p_out_valid), .out_ready(out_ready), .out_data(p_out_data),
        .full(p_full), .empty(p_empty), .occupancy(p_occupancy)
    );

    fifo_sync_instrumented #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) instrumented (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(i_in_ready), .in_data(in_data),
        .out_valid(i_out_valid), .out_ready(out_ready), .out_data(i_out_data),
        .full(i_full), .empty(i_empty), .occupancy(i_occupancy),
        .proof_addr(proof_addr),
        .proof_wr_ptr(proof_wr_ptr),
        .proof_rd_ptr(proof_rd_ptr),
        .proof_mem_word(proof_mem_word)
    );

    // Both designs have synchronous reset. Align the first sampled edge.
    initial assume(!rst_n);
    logic first_edge = 1'b1;
    logic reset_sampled = 1'b0;

    always @(posedge clk) begin
        if (first_edge)
            assume(!rst_n);
        first_edge <= 1'b0;
        if (!rst_n)
            reset_sampled <= 1'b1;

        if (reset_sampled) begin
            assert(p_in_ready  == i_in_ready);
            assert(p_out_valid == i_out_valid);
            assert(p_full      == i_full);
            assert(p_empty     == i_empty);
            assert(p_occupancy == i_occupancy);
            // Compare on every sampled cycle, including when out_valid=0:
            // this design's output is a registered last-read value.
            assert(p_out_data  == i_out_data);
        end
    end

    // Nonvacuity witnesses: reset was sampled and meaningful traffic occurs.
    logic saw_write = 1'b0;
    logic saw_read = 1'b0;
    logic saw_simultaneous = 1'b0;
    always @(posedge clk) begin
        if (!rst_n) begin
            saw_write <= 1'b0;
            saw_read <= 1'b0;
            saw_simultaneous <= 1'b0;
        end else if (reset_sampled) begin
            if (in_valid && p_in_ready)
                saw_write <= 1'b1;
            if (p_out_valid && out_ready)
                saw_read <= 1'b1;
            if (in_valid && p_in_ready && p_out_valid && out_ready)
                saw_simultaneous <= 1'b1;
        end
        if (reset_sampled && rst_n) begin
            cover(saw_write && saw_read);
            cover(saw_simultaneous);
        end
    end
endmodule
