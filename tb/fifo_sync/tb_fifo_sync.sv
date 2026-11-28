`timescale 1ns/1ps

// Independent transaction-level reference model for rtl/common/fifo_sync.sv.
// No DUT internal hierarchical references or mirrored circular pointers.
module tb_fifo_sync #(
    parameter integer DATA_WIDTH = 8,
    parameter integer DEPTH = 4
);
    localparam integer COUNT_WIDTH = $clog2(DEPTH + 1);

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst_n = 1'b0;
    reg in_valid = 1'b0;
    wire in_ready;
    reg [DATA_WIDTH-1:0] in_data = {DATA_WIDTH{1'b0}};
    wire out_valid;
    reg out_ready = 1'b0;
    wire [DATA_WIDTH-1:0] out_data;
    wire full, empty;
    wire [COUNT_WIDTH-1:0] occupancy;

    fifo_sync #(.DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data),
        .full(full), .empty(empty), .occupancy(occupancy)
    );

    // Reference storage is a *linear transaction queue*: pop shifts entries.
    // It does not reproduce the DUT's circular-address implementation.
    reg [DATA_WIDTH-1:0] queue [0:DEPTH-1];
    reg [DATA_WIDTH-1:0] expected_out;
    integer count;
    integer initialized;
    integer cycles, accepted_writes, accepted_reads, concurrent_ops;
    integer blocked_writes, blocked_reads, full_hits, empty_hits;
    integer read_wraps, write_wraps, reads_since_reset, writes_since_reset;
    integer resets, checks;
    integer i, j, random_cycles;
    reg [31:0] seed, prng, random_bits;
    reg wr, rd;
    reg [DATA_WIDTH-1:0] expected_read_data;
    reg [1023:0] vcd_file;

    function automatic [31:0] next_random(input [31:0] x);
        reg [31:0] y;
        begin
            y = x;
            y = y ^ (y << 13);
            y = y ^ (y >> 17);
            y = y ^ (y << 5);
            next_random = y;
        end
    endfunction

    task automatic check_state(input [127:0] phase);
        begin
            checks = checks + 1;
            if (occupancy !== count ||
                empty !== (count == 0) ||
                full !== (count == DEPTH) ||
                in_ready !== (count < DEPTH) ||
                out_valid !== (count > 0) ||
                out_data !== expected_out) begin
                $display("FAIL phase=%0s cycle=%0d DW=%0d DEPTH=%0d", phase, cycles, DATA_WIDTH, DEPTH);
                $display(" model count=%0d data=%h empty=%b full=%b ready=%b valid=%b", count, expected_out,
                         (count == 0), (count == DEPTH), (count < DEPTH), (count > 0));
                $display(" DUT   count=%0d data=%h empty=%b full=%b ready=%b valid=%b", occupancy, out_data,
                         empty, full, in_ready, out_valid);
                $fatal(1, "FIFO scoreboard mismatch");
            end
        end
    endtask

    // Inputs change on negedge; reference updates on posedge; DUT checked
    // after nonblocking assignments settle. This avoids simulator races.
    task automatic cycle_step(
        input reg reset_n_next,
        input reg producer_valid,
        input reg [DATA_WIDTH-1:0] producer_data,
        input reg consumer_ready
    );
        begin
            @(negedge clk);
            rst_n = reset_n_next;
            in_valid = producer_valid;
            in_data = producer_data;
            out_ready = consumer_ready;
            #1;
            if (initialized) check_state("pre-edge");

            wr = (producer_valid && count < DEPTH);
            rd = (consumer_ready && count > 0);
            if (rd) expected_read_data = queue[0];

            @(posedge clk);
            if (!reset_n_next) begin
                count = 0;
                expected_out = {DATA_WIDTH{1'b0}};
                reads_since_reset = 0;
                writes_since_reset = 0;
                resets = resets + 1;
            end else begin
                if (count == DEPTH) full_hits = full_hits + 1;
                if (count == 0) empty_hits = empty_hits + 1;
                if (producer_valid && !wr) blocked_writes = blocked_writes + 1;
                if (consumer_ready && !rd) blocked_reads = blocked_reads + 1;
                if (wr && rd) concurrent_ops = concurrent_ops + 1;

                if (rd) begin
                    expected_out = expected_read_data;
                    for (integer k = 0; k < DEPTH-1; k = k + 1)
                        queue[k] = queue[k+1];
                    count = count - 1;
                    accepted_reads = accepted_reads + 1;
                    reads_since_reset = reads_since_reset + 1;
                    if ((reads_since_reset % DEPTH) == 0) read_wraps = read_wraps + 1;
                end
                if (wr) begin
                    queue[count] = producer_data;
                    count = count + 1;
                    accepted_writes = accepted_writes + 1;
                    writes_since_reset = writes_since_reset + 1;
                    if ((writes_since_reset % DEPTH) == 0) write_wraps = write_wraps + 1;
                end
            end
            cycles = cycles + 1;
            initialized = 1;
            #1;
            check_state("post-edge");
        end
    endtask

    initial begin
        if (DATA_WIDTH < 1 || DEPTH < 1) $fatal(1, "Illegal testbench parameter");
        cycles = 0; checks = 0; count = 0; initialized = 0;
        expected_out = {DATA_WIDTH{1'b0}};
        accepted_writes = 0; accepted_reads = 0; concurrent_ops = 0;
        blocked_writes = 0; blocked_reads = 0; full_hits = 0; empty_hits = 0;
        read_wraps = 0; write_wraps = 0; reads_since_reset = 0;
        writes_since_reset = 0; resets = 0;
        seed = 32'h8badf00d;
        random_cycles = 2000;
        if ($value$plusargs("SEED=%d", seed)) begin end
        if ($value$plusargs("CYCLES=%d", random_cycles)) begin end
        if (seed == 0) seed = 32'h1;
        prng = seed;
        if ($value$plusargs("VCD_FILE=%s", vcd_file)) begin
            $dumpfile(vcd_file);
            $dumpvars(0, tb_fifo_sync);
        end
        $display("START fifo_sync DW=%0d DEPTH=%0d SEED=%0d RANDOM_CYCLES=%0d", DATA_WIDTH, DEPTH, seed, random_cycles);

        // Directed: synchronous reset, idle/empty read, nominal write/read.
        cycle_step(0, 0, 0, 0);
        cycle_step(0, 1, 7, 1);
        cycle_step(1, 0, 0, 1);
        cycle_step(1, 1, 8'h42, 0);
        cycle_step(1, 0, 0, 0);
        cycle_step(1, 0, 0, 1);
        cycle_step(1, 0, 0, 1);

        // Directed: fill exactly to DEPTH, reject write at full,
        // simultaneous requested read/write at full (write rejected).
        for (i = 0; i < DEPTH; i = i + 1)
            cycle_step(1, 1, (i * 13 + 8'h51), 0);
        cycle_step(1, 1, 8'hac, 0);
        cycle_step(1, 1, 8'had, 1);
        // Refill the vacated slot then exercise simultaneous operation.
        cycle_step(1, 1, 8'hae, 0);
        // Drain to empty, and reject empty reads.
        for (i = 0; i < DEPTH + 2; i = i + 1)
            cycle_step(1, 0, 0, 1);

        // Directed: sustained simultaneous accepted operations, many wraps.
        cycle_step(1, 1, 8'h33, 0);
        for (i = 0; i < 3 * DEPTH + 5; i = i + 1)
            cycle_step(1, 1, (i * 7 + 8'h20), 1);
        // Reset with live data and attempted traffic.
        cycle_step(0, 1, 8'hfa, 1);
        cycle_step(1, 0, 0, 1);

        // Seeded random regression: varying traffic, stalls, occasional reset.
        for (j = 0; j < random_cycles; j = j + 1) begin
            prng = next_random(prng);
            random_bits = prng;
            if (j != 0 && (j % 307) == 0)
                cycle_step(0, random_bits[0], random_bits, random_bits[1]);
            else
                cycle_step(1, random_bits[0] | random_bits[3], random_bits,
                           random_bits[1] | random_bits[5]);
        end

        // Finish by draining whatever remains.
        for (i = 0; i < DEPTH + 1; i = i + 1)
            cycle_step(1, 0, 0, 1);

        $display("COVER cycles=%0d checks=%0d resets=%0d writes=%0d reads=%0d concurrent=%0d", cycles, checks,
                 resets, accepted_writes, accepted_reads, concurrent_ops);
        $display("COVER full_hits=%0d empty_hits=%0d blocked_writes=%0d blocked_reads=%0d write_wraps=%0d read_wraps=%0d",
                 full_hits, empty_hits, blocked_writes, blocked_reads, write_wraps, read_wraps);
        // Accepted concurrent transfers are reachable only when DEPTH > 1.
        // DEPTH=1 is either empty (read blocked) or full (write blocked).
        if (!(accepted_writes > 0 && accepted_reads > 0 &&
              (DEPTH == 1 ? concurrent_ops == 0 : concurrent_ops > 0) &&
              full_hits > 0 && empty_hits > 0 && blocked_writes > 0 && blocked_reads > 0 &&
              write_wraps > 0 && read_wraps > 0))
            $fatal(1, "Required directed coverage not achieved");
        if (count != 0) $fatal(1, "Reference queue not empty at end");
        $display("PASS fifo_sync DW=%0d DEPTH=%0d SEED=%0d", DATA_WIDTH, DEPTH, seed);
        $finish;
    end
endmodule
