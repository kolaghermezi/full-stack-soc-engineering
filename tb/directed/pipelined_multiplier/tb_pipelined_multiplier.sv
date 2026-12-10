`timescale 1ns/1ps
`default_nettype none

module tb_pipelined_multiplier #(
    parameter integer DATA_WIDTH = 16
);
    localparam integer PW = 2 * DATA_WIDTH;

    reg clk = 0;
    reg rst_n = 0;
    reg in_valid = 0;
    reg [DATA_WIDTH-1:0] a = 0, b = 0;
    wire out_valid;
    wire [PW-1:0] product;

    pipelined_multiplier #(.DATA_WIDTH(DATA_WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .a(a), .b(b),
        .out_valid(out_valid), .product(product)
    );

    // Full-product arithmetic oracle: no partial-product split or "*".
    function automatic [PW-1:0] reference_product(
        input reg [DATA_WIDTH-1:0] av,
        input reg [DATA_WIDTH-1:0] bv
    );
        reg [PW-1:0] extended_a, result;
        begin
            extended_a = {{DATA_WIDTH{1'b0}}, av};
            result = '0;
            for (integer i = 0; i < DATA_WIDTH; i++)
                if (bv[i])
                    result = result + (extended_a << i);
            reference_product = result;
        end
    endfunction

    bit pending = 0;
    reg [PW-1:0] pending_product = 0;
    integer cycles = 0, accepted = 0, produced = 0, flushed = 0;
    integer bubbles = 0, consecutive = 0, reset_full = 0;
    bit previous_output = 0;
    integer seed = 101;
    reg [31:0] rng = 1;

    function automatic [31:0] random_word;
        begin
            rng = rng ^ (rng << 13);
            rng = rng ^ (rng >> 17);
            rng = rng ^ (rng << 5);
            random_word = rng;
        end
    endfunction

    function automatic [DATA_WIDTH-1:0] random_operand;
        reg [31:0] word;
        begin
            for (integer i = 0; i < DATA_WIDTH; i++) begin
                if ((i % 32) == 0)
                    word = random_word();
                random_operand[i] = word[i % 32];
            end
        end
    endfunction

    task automatic step(
        input bit reset_n,
        input bit valid_in,
        input reg [DATA_WIDTH-1:0] av,
        input reg [DATA_WIDTH-1:0] bv
    );
        bit expected_valid;
        reg [PW-1:0] expected_product;
        begin
            clk = 0;
            rst_n = reset_n;
            in_valid = valid_in;
            a = av;
            b = bv;
            #2;

            // The previous edge's input becomes this edge's output.
            expected_valid = reset_n && pending;
            expected_product = pending_product;

            if (!reset_n) begin
                if (pending && out_valid === 1'b1)
                    reset_full++;
                if (pending)
                    flushed++;
                pending = 0;
            end else begin
                pending = valid_in;
                if (valid_in) begin
                    pending_product = reference_product(av, bv);
                    accepted++;
                end else
                    bubbles++;
            end

            clk = 1;
            #2;

            if (out_valid !== expected_valid)
                $fatal(1, "VALID/latency mismatch W=%0d cycle=%0d",
                       DATA_WIDTH, cycles);

            if (expected_valid) begin
                if (product !== expected_product)
                    $fatal(1,
                        "PRODUCT mismatch W=%0d cycle=%0d got=%h expected=%h",
                        DATA_WIDTH, cycles, product, expected_product);
                produced++;
                if (previous_output)
                    consecutive++;
            end
            previous_output = expected_valid;

            if (accepted != produced + flushed + (pending ? 1 : 0))
                $fatal(1, "Conservation failure");

            clk = 0;
            #1;
            cycles++;
        end
    endtask

    initial begin : run
        reg [DATA_WIDTH-1:0] av, bv;
        reg [31:0] r;
        bit valid_next, reset_next;
        integer before_produced;

        if ($value$plusargs("SEED=%d", seed)) begin end
        rng = 32'(seed) ^ 32'hA5967D31;
        if (rng == 0) rng = 1;

        step(0, 0, '0, '0);

        // Zero, identity, maximum unsigned operands, and bubbles.
        step(1, 1, '0, '1);
        step(1, 1, '1, '0);
        step(1, 1, DATA_WIDTH'(1), '1);
        step(1, 1, '1, DATA_WIDTH'(1));
        step(1, 1, '1, '1);
        step(1, 0, '1, '1);
        step(1, 0, '0, '0);

        // Exhaustive arithmetic for the smallest configurations.
        if (DATA_WIDTH <= 3) begin
            for (integer x = 0; x < (1 << DATA_WIDTH); x++)
                for (integer y = 0; y < (1 << DATA_WIDTH); y++)
                    step(1, 1, DATA_WIDTH'(x), DATA_WIDTH'(y));
        end

        // Every pair of operand bit positions, including the split boundary.
        for (integer i = 0; i < DATA_WIDTH; i++)
            for (integer j = 0; j < DATA_WIDTH; j++)
                step(1, 1,
                     DATA_WIDTH'(1) << i, DATA_WIDTH'(1) << j);

        // A full-rate window must produce exactly 100 consecutive results.
        step(1, 1, '1, '1);
        before_produced = produced;
        for (integer i = 0; i < 100; i++)
            step(1, 1, DATA_WIDTH'(i), DATA_WIDTH'(i + 1));
        if (produced - before_produced != 100)
            $fatal(1, "Throughput failure");

        // Both valid registers are high before reset; reset overrides input.
        step(1, 1, '1, '1);
        step(1, 1, '1, '1);
        step(0, 1, '1, '1);
        step(0, 1, '0, '0);
        step(1, 0, '0, '0);
        step(1, 1, DATA_WIDTH'(1), DATA_WIDTH'(1));

        // Random operands, valid bubbles, and periodic reset.
        for (integer i = 0; i < 5000; i++) begin
            av = random_operand();
            bv = random_operand();
            r = random_word();
            valid_next = ((r % 100) < 75);
            reset_next = ((i % 997) != 996);
            step(reset_next, valid_next, av, bv);
        end

        // Drain and verify no extra or stale valid outputs.
        repeat (3)
            step(1, 0, '0, '0);

        if (pending || out_valid !== 0 ||
            accepted != produced + flushed)
            $fatal(1, "Final drain/accounting failure");

        if (bubbles == 0 || consecutive < 100 || reset_full == 0)
            $fatal(1, "Missing required stimulus events");

        $display("PASS: multiplier W=%0d seed=%0d cycles=%0d accepted=%0d produced=%0d flushed=%0d bubbles=%0d consecutive=%0d reset_full=%0d",
                 DATA_WIDTH, seed, cycles, accepted, produced, flushed,
                 bubbles, consecutive, reset_full);
        $finish;
    end
endmodule

`default_nettype wire
