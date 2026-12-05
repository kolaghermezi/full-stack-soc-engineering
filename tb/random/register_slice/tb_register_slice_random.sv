`timescale 1ns/1ps
`default_nettype none

module tb_register_slice_random #(
    parameter int unsigned DATA_WIDTH = 32,
    parameter int unsigned TEST_CYCLES = 6000
);

    logic clk = 1'b0;
    logic rst_n = 1'b0;

    logic [DATA_WIDTH-1:0] s_data = '0;
    logic s_valid = 1'b0;
    wire s_ready;

    wire [DATA_WIDTH-1:0] m_data;
    wire m_valid;
    logic m_ready = 1'b0;

    register_slice #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .s_data(s_data),
        .s_valid(s_valid),
        .s_ready(s_ready),
        .m_data(m_data),
        .m_valid(m_valid),
        .m_ready(m_ready)
    );

    // Independent one-entry transaction scoreboard.
    logic [DATA_WIDTH-1:0] expected_data = '0;
    bit occupied = 1'b0;
    bit initialized = 1'b0;

    logic [31:0] rng_state;
    integer seed;

    int unsigned cycles = 0;
    int unsigned accepted = 0;
    int unsigned delivered = 0;
    int unsigned flushed = 0;
    int unsigned stalls = 0;
    int unsigned simultaneous = 0;
    int unsigned resets = 0;

    function logic [31:0] next_random();
        logic [31:0] x;
        begin
            x = rng_state;
            x = x ^ (x << 13);
            x = x ^ (x >> 17);
            x = x ^ (x << 5);
            rng_state = x;
            next_random = x;
        end
    endfunction

    function logic [DATA_WIDTH-1:0] random_data();
        logic [DATA_WIDTH-1:0] result;
        logic [31:0] word;
        begin
            result = '0;

            for (int i = 0; i < DATA_WIDTH; i += 32) begin
                word = next_random();

                for (int j = 0; j < 32; j++) begin
                    if (i + j < DATA_WIDTH)
                        result[i+j] = word[j];
                end
            end

            random_data = result;
        end
    endfunction

    task automatic check_outputs;
        logic expected_ready;
        begin
            expected_ready = !occupied || m_ready;

            if (m_valid !== occupied)
                $fatal(1,
                    "VALID mismatch W=%0d cycle=%0d",
                    DATA_WIDTH, cycles);

            if (s_ready !== expected_ready)
                $fatal(1,
                    "READY mismatch W=%0d cycle=%0d",
                    DATA_WIDTH, cycles);

            if (occupied && m_data !== expected_data)
                $fatal(1,
                    "DATA mismatch W=%0d cycle=%0d got=%h expected=%h",
                    DATA_WIDTH, cycles, m_data, expected_data);
        end
    endtask

    task automatic step(
        input logic reset_n,
        input logic input_valid,
        input logic [DATA_WIDTH-1:0] input_data,
        input logic output_ready,
        output bit input_accepted
    );
        bit output_accepted;
        begin
            clk = 1'b0;

            rst_n = reset_n;
            s_valid = input_valid;
            s_data = input_data;
            m_ready = output_ready;

            #2;

            if (initialized)
                check_outputs();

            input_accepted =
                reset_n && input_valid && (!occupied || output_ready);

            output_accepted =
                reset_n && occupied && output_ready;

            if (!reset_n) begin

                if (occupied)
                    flushed++;

                occupied = 1'b0;
                resets++;

            end else begin

                if (occupied && !output_ready)
                    stalls++;

                if (input_accepted)
                    accepted++;

                if (output_accepted)
                    delivered++;

                if (input_accepted && output_accepted)
                    simultaneous++;

                // Remove the old transaction first.
                if (output_accepted)
                    occupied = 1'b0;

                // Then append the newly accepted transaction.
                if (input_accepted) begin
                    expected_data = input_data;
                    occupied = 1'b1;
                end

            end

            clk = 1'b1;

            if (!reset_n)
                initialized = 1'b1;

            #2;

            check_outputs();

            clk = 1'b0;
            #1;

            cycles++;

            if (accepted != delivered + flushed +
                            (occupied ? 1 : 0))
                $fatal(1,
                    "CONSERVATION failure W=%0d cycle=%0d",
                    DATA_WIDTH, cycles);
        end
    endtask

    initial begin : test
        bit pending;
        bit fire;
        bit ready_next;
        bit reset_next;

        logic [DATA_WIDTH-1:0] pending_data;
        logic [31:0] r;

        seed = 101;
        if ($value$plusargs("SEED=%d", seed)) begin end

        rng_state = 32'(seed) ^ 32'hA596_7D31;

        if (rng_state == 0)
            rng_state = 32'h1;

        pending = 1'b0;
        pending_data = '0;

        // Establish known synchronous-reset state.
        step(0, 0, '0, 0, fire);

        for (int i = 0; i < TEST_CYCLES; i++) begin

            // Generate a new word only if the previous
            // word is not waiting for acceptance.
            if (!pending) begin
                r = next_random();

                if ((r % 100) < 75) begin
                    pending = 1'b1;
                    pending_data = random_data();
                end
            end

            r = next_random();

            // Mixed traffic, prolonged stalls, and
            // sustained full-throughput windows.
            if ((i % 251) < 40)
                ready_next = 1'b0;
            else if ((i % 251) < 100)
                ready_next = 1'b1;
            else
                ready_next = ((r % 100) < 65);

            // Periodic synchronous reset.
            reset_next = ((i % 997) != 996);

            step(
                reset_next,
                pending,
                pending_data,
                ready_next,
                fire
            );

            // A reset cancels the producer transaction.
            // Otherwise a stalled producer holds its word.
            if (!reset_next || fire)
                pending = 1'b0;
        end

        // Drain any outstanding producer transaction.
        // Then drain the register slice.
        for (int i = 0; i < 4; i++) begin
            step(1, pending, pending_data, 1, fire);

            if (fire)
                pending = 1'b0;
        end

        if (pending || occupied)
            $fatal(1, "Final drain incomplete");

        if (accepted == 0 ||
            delivered == 0 ||
            stalls == 0 ||
            simultaneous == 0)
            $fatal(1, "Insufficient traffic coverage");

        if (accepted != delivered + flushed)
            $fatal(1, "Final conservation failure");

        $display(
            "PASS: DATA_WIDTH=%0d seed=%0d cycles=%0d accepted=%0d delivered=%0d flushed=%0d stalls=%0d simultaneous=%0d resets=%0d",
            DATA_WIDTH,
            seed,
            cycles,
            accepted,
            delivered,
            flushed,
            stalls,
            simultaneous,
            resets
        );

        $finish;
    end

endmodule

`default_nettype wire
