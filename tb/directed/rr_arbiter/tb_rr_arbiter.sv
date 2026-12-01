`timescale 1ns/1ps
`default_nettype none

module tb_rr_arbiter #(
    parameter int NUM_REQ = 4
);

    logic clk;
    logic rst_n;
    logic [NUM_REQ-1:0] req;
    logic advance;

    wire [NUM_REQ-1:0] grant;
    wire grant_valid;

    integer model_ptr;
    integer cycles;
    integer accepted;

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

    // Independent behavioral reference:
    // circular search using modular indexing.
    task automatic check_and_step(
        input logic [NUM_REQ-1:0] request_vector,
        input logic accept_grant
    );

        logic [NUM_REQ-1:0] expected_grant;
        logic expected_valid;

        integer expected_winner;
        integer candidate;

        begin
            clk     = 1'b0;
            req     = request_vector;
            advance = accept_grant;

            #1;

            expected_grant  = '0;
            expected_valid  = 1'b0;
            expected_winner = -1;

            for (integer k = 0; k < NUM_REQ; k++) begin

                candidate = (model_ptr + k) % NUM_REQ;

                if (!expected_valid &&
                    request_vector[candidate]) begin

                    expected_grant[candidate] = 1'b1;
                    expected_valid = 1'b1;
                    expected_winner = candidate;
                end
            end

            if ((grant !== expected_grant) ||
                (grant_valid !== expected_valid)) begin

                $display("FAIL: NUM_REQ=%0d cycle=%0d",
                         NUM_REQ, cycles);

                $display("  model_ptr=%0d", model_ptr);
                $display("  req=%b advance=%b",
                         req, advance);
                $display("  expected grant=%b valid=%b",
                         expected_grant, expected_valid);
                $display("  actual grant=%b valid=%b",
                         grant, grant_valid);

                $fatal(1, "Arbitration mismatch");
            end

            // Active clock edge.
            clk = 1'b1;
            #1;

            // Advance the independent reference model.
            if (expected_valid && accept_grant) begin
                model_ptr = (expected_winner + 1) % NUM_REQ;
                accepted = accepted + 1;
            end

            clk = 1'b0;
            #1;

            cycles = cycles + 1;
        end

    endtask

    initial begin : main_test

        logic [NUM_REQ-1:0] vector;

        clk       = 1'b0;
        rst_n     = 1'b0;
        req       = '0;
        advance   = 1'b0;

        model_ptr = 0;
        cycles    = 0;
        accepted  = 0;

        // Apply synchronous reset.
        #1;
        clk = 1'b1;
        #1;
        clk = 1'b0;
        #1;

        rst_n = 1'b1;

        // Test 1: No requests.
        $display("TEST 1: Idle");
        repeat (5)
            check_and_step('0, 1'b1);

        // Test 2: Each requester individually.
        $display("TEST 2: Single requester");

        for (integer i = 0; i < NUM_REQ; i++) begin
            vector = '0;
            vector[i] = 1'b1;

            check_and_step(vector, 1'b1);
        end

        // Test 3: Continuous full contention.
        $display("TEST 3: Full contention");

        repeat (NUM_REQ * 4)
            check_and_step('1, 1'b1);

        // Test 4: No advancement during a stall.
        $display("TEST 4: Stalled arbitration");

        repeat (NUM_REQ * 3)
            check_and_step('1, 1'b0);

        // Resume arbitration.
        repeat (NUM_REQ * 2)
            check_and_step('1, 1'b1);

        // Test 5: Sparse competing requests.
        $display("TEST 5: Sparse contention");

        for (integer i = 0; i < NUM_REQ * 4; i++) begin
            vector = '0;

            vector[i % NUM_REQ] = 1'b1;
            vector[(i + 2) % NUM_REQ] = 1'b1;

            check_and_step(vector, 1'b1);
        end

        // Test 6: Alternate advancement.
        $display("TEST 6: Alternating acceptance");

        for (integer i = 0; i < NUM_REQ * 8; i++) begin
            vector = '1;
            check_and_step(vector, (i % 2) == 0);
        end

        // Test 7: Exhaustive request patterns for
        // smaller requester counts.
        if (NUM_REQ <= 8) begin
            $display("TEST 7: Exhaustive request masks");

            for (integer mask = 0;
                 mask < (1 << NUM_REQ);
                 mask++) begin

                vector = NUM_REQ'(mask);

                check_and_step(vector, (mask % 3) != 0);
            end
        end


        // Test 8: Reset during active contention.
        $display("TEST 8: Synchronous reset during contention");

        // Move the pointer away from zero for NUM_REQ > 1.
        vector = '0;
        vector[0] = 1'b1;
        check_and_step(vector, 1'b1);

        // All requesters are now requesting.
        // Reset must override advance and restore priority zero.
        clk     = 1'b0;
        req     = '1;
        advance = 1'b1;
        rst_n   = 1'b0;

        #1;
        clk = 1'b1;
        #1;
        clk = 1'b0;
        #1;

        model_ptr = 0;
        rst_n = 1'b1;

        // With all requests asserted, requester zero must win.
        // Do not advance the pointer during this observation.
        check_and_step('1, 1'b0);

        // Check that round-robin rotation resumes after reset.
        repeat (NUM_REQ * 2)
            check_and_step('1, 1'b1);

        // Final idle state.
        repeat (3)
            check_and_step('0, 1'b0);

        $display(
            "PASS: NUM_REQ=%0d cycles=%0d accepted=%0d",
            NUM_REQ, cycles, accepted
        );

        $finish;
    end

endmodule

`default_nettype wire
