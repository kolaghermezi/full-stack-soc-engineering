`timescale 1ns/1ps
`default_nettype none

module tb_rr_arbiter_random #(
    parameter int NUM_REQ = 4
);

    localparam int TEST_CYCLES = 10029;

    logic clk;
    logic rst_n;
    logic [NUM_REQ-1:0] req;
    logic advance;

    wire [NUM_REQ-1:0] grant;
    wire grant_valid;

    integer model_ptr;
    integer cycles;
    integer accepted;
    integer reset_count;
    integer stalled_count;
    integer idle_count;
    integer contention_count;
    integer fairness_checks;

    int unsigned rng_state;
    int unsigned seed;

    rr_arbiter #(
        .NUM_REQ(NUM_REQ)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .req(req),
        .advance(advance),
        .grant(grant),
        .grant_valid(grant_valid)
    );

    // Deterministic xorshift32 PRNG.
    function automatic int unsigned rand32();
        rng_state ^= rng_state << 13;
        rng_state ^= rng_state >> 17;
        rng_state ^= rng_state << 5;
        return rng_state;
    endfunction

    // Independent circular-priority reference model.
    task automatic calculate_expected(
        input  integer ptr,
        input  logic [NUM_REQ-1:0] requests,
        output logic [NUM_REQ-1:0] expected_grant,
        output logic expected_valid,
        output integer expected_winner
    );
        integer idx;

        begin
            expected_grant  = '0;
            expected_valid  = 1'b0;
            expected_winner = -1;

            for (integer k = 0; k < NUM_REQ; k++) begin
                idx = (ptr + k) % NUM_REQ;

                if (!expected_valid && requests[idx]) begin
                    expected_grant[idx] = 1'b1;
                    expected_valid = 1'b1;
                    expected_winner = idx;
                end
            end
        end
    endtask

    task automatic check_outputs(
        input logic [NUM_REQ-1:0] expected_grant,
        input logic expected_valid
    );
        begin
            if ((grant !== expected_grant) ||
                (grant_valid !== expected_valid) ||
                !$onehot0(grant) ||
                ((grant & ~req) !== '0) ||
                (grant_valid !== (|req))) begin

                $display("FAIL: NUM_REQ=%0d seed=%0d cycle=%0d",
                         NUM_REQ, seed, cycles);
                $display("  model_ptr=%0d rst_n=%b", model_ptr, rst_n);
                $display("  req=%b advance=%b", req, advance);
                $display("  expected grant=%b valid=%b",
                         expected_grant, expected_valid);
                $display("  actual grant=%b valid=%b",
                         grant, grant_valid);

                $fatal(1, "Randomized arbitration mismatch");
            end
        end
    endtask

    task automatic step(
        input logic [NUM_REQ-1:0] request_vector,
        input logic accept_grant,
        input logic reset_n_value
    );

        logic [NUM_REQ-1:0] expected_grant;
        logic expected_valid;
        integer expected_winner;

        begin
            clk     = 1'b0;
            req     = request_vector;
            advance = accept_grant;
            rst_n   = reset_n_value;

            #1;

            // Synchronous reset has not taken effect yet.
            // Compare only when not applying reset.
            if (rst_n) begin
                calculate_expected(
                    model_ptr, req,
                    expected_grant,
                    expected_valid,
                    expected_winner
                );

                check_outputs(expected_grant, expected_valid);
            end

            // Clock the DUT.
            clk = 1'b1;

            // Update independent expected state at the edge.
            if (!rst_n) begin
                model_ptr = 0;
                reset_count++;
            end
            else if (expected_valid && advance) begin
                model_ptr = (expected_winner + 1) % NUM_REQ;
                accepted++;
            end

            if (rst_n) begin
                if (req == '0)
                    idle_count++;

                if ($countones(req) > 1)
                    contention_count++;

                if (expected_valid && !advance)
                    stalled_count++;
            end

            #1;

            // After the edge, verify the resulting priority.
            calculate_expected(
                model_ptr, req,
                expected_grant,
                expected_valid,
                expected_winner
            );

            check_outputs(expected_grant, expected_valid);

            clk = 1'b0;
            #1;

            cycles++;
        end
    endtask

    initial begin : main_test
        logic [NUM_REQ-1:0] vector;
        int unsigned r;
        int unsigned mode;
        logic [((NUM_REQ > 1) ? $clog2(NUM_REQ) : 1)-1:0] random_index;
        logic random_bit;

        seed = 32'd101;

        if (!$value$plusargs("SEED=%d", seed))
            seed = 32'd101;

        rng_state = (seed == 0) ? 32'd1 : seed;

        clk = 1'b0;
        rst_n = 1'b0;
        req = '0;
        advance = 1'b0;

        model_ptr = 0;
        cycles = 0;
        accepted = 0;
        reset_count = 0;
        stalled_count = 0;
        idle_count = 0;
        contention_count = 0;
        fairness_checks = 0;

        // Establish initial synchronous reset.
        step('0, 1'b0, 1'b0);

        for (integer t = 0; t < TEST_CYCLES; t++) begin

            r = rand32();
            mode = r % 8;
            vector = '0;

            case (mode)
                0: vector = '0;
                1: vector = '1;

                2: begin
                    random_index = ((NUM_REQ > 1) ? $clog2(NUM_REQ) : 1)'(rand32() % NUM_REQ);
                    vector[random_index] = 1'b1;
                end

                3: begin
                    random_index = ((NUM_REQ > 1) ? $clog2(NUM_REQ) : 1)'(rand32() % NUM_REQ);
                    vector[random_index] = 1'b1;
                    random_index = ((NUM_REQ > 1) ? $clog2(NUM_REQ) : 1)'(rand32() % NUM_REQ);
                    vector[random_index] = 1'b1;
                end

                4: begin
                    // Sparse requests.
                    for (integer j = 0; j < NUM_REQ; j++)
                        vector[j] = ((rand32() % 4) == 0);
                end

                5: begin
                    // Dense requests.
                    for (integer j = 0; j < NUM_REQ; j++)
                        vector[j] = ((rand32() % 4) != 0);
                end

                6: begin
                    // Retain the preceding request mask.
                    vector = req;
                end

                default: begin
                    for (integer j = 0; j < NUM_REQ; j++)
                        begin
                            random_bit = 1'(rand32());
                            vector[j] = random_bit;
                        end
                end
            endcase

            r = rand32();

            // Occasional synchronous reset under traffic.
            if ((t > 0) && ((r % 97) == 0)) begin
                step(vector, 1'b1, 1'b0);
            end
            else begin
                // Approximately 75% acceptance probability.
                step(vector, ((r % 4) != 0), 1'b1);
            end
        end

        // Explicit bounded-fairness exercise:
        // all requests remain asserted and every grant
        // is accepted. Each requester should win twice.
        step('0, 1'b0, 1'b0);

        for (integer round = 0; round < 2; round++) begin
            for (integer winner = 0; winner < NUM_REQ; winner++) begin
                vector = '0;
                vector[winner] = 1'b1;

                // Verify the current priority using full
                // contention, without advancing.
                step('1, 1'b0, 1'b1);

                // Then accept a grant under full contention.
                step('1, 1'b1, 1'b1);

                fairness_checks++;
            end
        end

        $display(
            "PASS: NUM_REQ=%0d seed=%0d cycles=%0d accepted=%0d resets=%0d stalls=%0d idle=%0d contention=%0d fairness=%0d",
            NUM_REQ, seed, cycles, accepted, reset_count,
            stalled_count, idle_count, contention_count,
            fairness_checks
        );

        $finish;
    end

endmodule

`default_nettype wire
