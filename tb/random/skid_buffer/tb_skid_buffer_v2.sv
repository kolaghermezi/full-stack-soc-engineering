`timescale 1ns/1ps
`default_nettype none

module tb_skid_buffer_v2 #(
    parameter integer DATA_WIDTH = 32,
    parameter integer CLEAR_DATA_ON_RESET = 0,
    parameter integer SEED = 42,
    parameter integer RANDOM_CYCLES = 10000
);

    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg in_valid = 0;
    wire in_ready;
    reg [DATA_WIDTH-1:0] in_data = '0;

    wire out_valid;
    reg out_ready = 0;
    wire [DATA_WIDTH-1:0] out_data;

    skid_buffer #(
        .DATA_WIDTH(DATA_WIDTH),
        .CLEAR_DATA_ON_RESET(CLEAR_DATA_ON_RESET)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data)
    );

    reg [DATA_WIDTH-1:0] reference [0:1];
    integer count = 0;
    integer head = 0;
    integer tail = 0;

    reg previous_source_stall = 0;
    reg [DATA_WIDTH-1:0] previous_source_data = '0;

    reg previous_output_stall = 0;
    reg [DATA_WIDTH-1:0] previous_output_data = '0;

    reg [31:0] rng;

    integer cycle_count = 0;
    integer pushes = 0;
    integer pops = 0;
    integer discarded = 0;

    integer full_stalls = 0;
    integer output_stalls = 0;
    integer simultaneous = 0;
    integer reset_with_data = 0;

    integer seen_empty = 0;
    integer seen_one = 0;
    integer seen_full = 0;

    function [31:0] next_random(input [31:0] x);
        reg [31:0] y;
        begin
            y = x ^ (x << 13);
            y = y ^ (y >> 17);
            y = y ^ (y << 5);
            next_random = y;
        end
    endfunction

    function [DATA_WIDTH-1:0] random_data();
        reg [DATA_WIDTH-1:0] value;
        integer bit_index;
        reg [31:0] word;
        begin
            value = '0;
            word = 0;

            for (bit_index = 0;
                 bit_index < DATA_WIDTH;
                 bit_index = bit_index + 1) begin

                if ((bit_index % 32) == 0) begin
                    rng = next_random(rng);
                    word = rng;
                end

                value[bit_index] = word[bit_index % 32];
            end

            random_data = value;
        end
    endfunction

    task automatic step(
        input reg do_reset,
        input reg request_valid,
        input reg request_ready,
        input reg [DATA_WIDTH-1:0] request_data
    );
        reg push;
        reg pop;
        reg [DATA_WIDTH-1:0] old_head;
        begin
            @(negedge clk);

            rst_n = !do_reset;
            out_ready = request_ready;

            // A stalled source must retain its pending beat.
            if (!do_reset && previous_source_stall) begin
                in_valid = 1'b1;
                in_data = previous_source_data;
            end
            else begin
                in_valid = request_valid;
                in_data = request_data;
            end

            #1;

            if (in_ready !== (rst_n && count < 2))
                $fatal(1,
                    "READY mismatch cycle=%0d count=%0d",
                    cycle_count, count);

            if (out_valid !== (rst_n && count > 0))
                $fatal(1,
                    "VALID mismatch cycle=%0d count=%0d",
                    cycle_count, count);

            if (out_valid && out_data !== reference[head])
                $fatal(1,
                    "DATA mismatch cycle=%0d expected=%h actual=%h",
                    cycle_count, reference[head], out_data);

            if (!do_reset && previous_output_stall) begin
                if (!out_valid ||
                    out_data !== previous_output_data)
                    $fatal(1, "Stalled output changed");
            end

            if (count == 0) seen_empty = seen_empty + 1;
            if (count == 1) seen_one = seen_one + 1;
            if (count == 2) seen_full = seen_full + 1;

            push = in_valid && in_ready;
            pop  = out_valid && out_ready;

            if (rst_n && count == 2 && in_valid)
                full_stalls = full_stalls + 1;

            if (out_valid && !out_ready)
                output_stalls = output_stalls + 1;

            if (push && pop)
                simultaneous = simultaneous + 1;

            previous_source_stall =
                rst_n && in_valid && !in_ready;

            previous_source_data = in_data;

            previous_output_stall =
                rst_n && out_valid && !out_ready;

            previous_output_data = out_data;

            @(posedge clk);

            if (do_reset) begin
                if (count > 0)
                    reset_with_data = reset_with_data + 1;

                discarded = discarded + count;
                count = 0;
                head = 0;
                tail = 0;

                previous_source_stall = 0;
                previous_output_stall = 0;
            end
            else begin
                if (pop) begin
                    old_head = reference[head];

                    if (out_data !== old_head)
                        $fatal(1, "Output changed at transfer edge");

                    head = (head + 1) % 2;
                    count = count - 1;
                    pops = pops + 1;
                end

                if (push) begin
                    reference[tail] = in_data;
                    tail = (tail + 1) % 2;
                    count = count + 1;
                    pushes = pushes + 1;
                end

                if (count < 0 || count > 2)
                    $fatal(1, "Scoreboard occupancy invalid");
            end

            if (pushes - pops - discarded != count)
                $fatal(1, "Transaction conservation failure");

            cycle_count = cycle_count + 1;

            // Let DUT nonblocking assignments settle.
            #1;
        end
    endtask

    integer i;
    reg [DATA_WIDTH-1:0] stimulus;

    initial begin
        rng = SEED;

        if (rng == 0)
            rng = 32'h1;

        $display(
            "START WIDTH=%0d RESET_CLEAR=%0d SEED=%0d",
            DATA_WIDTH, CLEAR_DATA_ON_RESET, SEED
        );

        step(1, 0, 0, '0);

        // Populate both slots.
        step(0, 1, 0, 'h11);
        step(0, 1, 0, 'h22);

        // Exercise full-buffer backpressure.
        step(0, 1, 0, 'h33);
        step(0, 1, 1, 'h44);

        // Exercise continuous simultaneous transfers.
        repeat (8)
            step(0, 1, 1, 'h55);

        // Drain with a compliant source.
        repeat (5)
            step(0, 0, 1, '0);

        // Reset while holding pending transactions.
        step(0, 1, 0, 'hAA);
        step(0, 1, 0, 'hBB);
        step(1, 0, 0, '0);

        // Randomized phase.
        for (i = 0; i < RANDOM_CYCLES; i = i + 1) begin
            rng = next_random(rng);
            stimulus = random_data();

            // Vary downstream backpressure.
            if ((i % 47) < 12)
                step(0, rng[0], 0, stimulus);
            else if ((i % 53) < 17)
                step(0, rng[0], 1, stimulus);
            else
                step(0, rng[0], rng[1], stimulus);
        end

        // Drain, allowing any stalled input to complete.
        repeat (8)
            step(0, 0, 1, '0);

        if (count != 0)
            $fatal(1, "Final scoreboard not empty");

        if (full_stalls == 0 ||
            output_stalls == 0 ||
            simultaneous == 0 ||
            reset_with_data == 0 ||
            seen_empty == 0 ||
            seen_one == 0 ||
            seen_full == 0)
            $fatal(1, "Required functional coverage missing");

        $display(
            "COVER full=%0d outstall=%0d simultaneous=%0d reset=%0d",
            full_stalls, output_stalls,
            simultaneous, reset_with_data
        );

        $display(
            "PASS WIDTH=%0d CLEAR=%0d SEED=%0d cycles=%0d push=%0d pop=%0d discard=%0d",
            DATA_WIDTH, CLEAR_DATA_ON_RESET, SEED,
            cycle_count, pushes, pops, discarded
        );

        $finish;
    end

    initial begin
        #2000000;
        $fatal(1, "Simulation timeout");
    end

endmodule

`default_nettype wire
