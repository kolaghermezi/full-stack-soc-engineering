`timescale 1ns/1ps
`default_nettype none

module tb_register_slice_chain #(
    parameter integer DATA_WIDTH = 32
);
    reg clk = 0;
    reg rst_n = 0;
    reg [DATA_WIDTH-1:0] s_data = 0;
    reg s_valid = 0;
    reg m_ready = 0;
    wire s_ready, mid_valid, mid_ready, m_valid;
    wire [DATA_WIDTH-1:0] mid_data, m_data;

    register_slice #(.DATA_WIDTH(DATA_WIDTH)) first_stage (
        .clk(clk), .rst_n(rst_n),
        .s_data(s_data), .s_valid(s_valid), .s_ready(s_ready),
        .m_data(mid_data), .m_valid(mid_valid), .m_ready(mid_ready)
    );
    register_slice #(.DATA_WIDTH(DATA_WIDTH)) second_stage (
        .clk(clk), .rst_n(rst_n),
        .s_data(mid_data), .s_valid(mid_valid), .s_ready(mid_ready),
        .m_data(m_data), .m_valid(m_valid), .m_ready(m_ready)
    );

    // End-to-end transaction queue; no access to DUT internal state.
    reg [DATA_WIDTH-1:0] queue [0:1];
    integer head = 0, tail = 0, count = 0;
    integer cycles = 0, accepted = 0, delivered = 0, flushed = 0;
    integer stalls = 0, simultaneous = 0, full_hits = 0;
    integer reset_full = 0;
    bit initialized = 0;
    reg [31:0] rng = 1;
    integer seed = 101;

    function automatic [31:0] random_word;
        begin
            rng = rng ^ (rng << 13);
            rng = rng ^ (rng >> 17);
            rng = rng ^ (rng << 5);
            random_word = rng;
        end
    endfunction

    function automatic [DATA_WIDTH-1:0] random_payload;
        reg [31:0] word;
        begin
            for (integer i = 0; i < DATA_WIDTH; i++) begin
                if ((i % 32) == 0)
                    word = random_word();
                random_payload[i] = word[i % 32];
            end
        end
    endfunction

    task automatic step(
        input bit reset_n,
        input bit valid_in,
        input reg [DATA_WIDTH-1:0] data_in,
        input bit ready_out,
        output bit fire
    );
        bit pop, stalled;
        reg [DATA_WIDTH-1:0] held;
        begin
            clk = 0;
            rst_n = reset_n;
            s_valid = valid_in;
            s_data = data_in;
            m_ready = ready_out;
            #2;

            fire = 0;
            pop = 0;
            stalled = 0;
            held = m_data;

            if (initialized) begin
                if (s_ready !== ((count < 2) || ready_out))
                    $fatal(1, "Chain ready mismatch cycle=%0d", cycles);

                if (m_valid === 1'b1) begin
                    if (count == 0)
                        $fatal(1, "Unexpected output");
                    if (m_data !== queue[head])
                        $fatal(1, "Order/data mismatch cycle=%0d", cycles);
                end else if (m_valid !== 1'b0)
                    $fatal(1, "Unknown output valid");

                if (count == 2 && m_valid !== 1'b1)
                    $fatal(1, "Full chain has no output");

                stalled = reset_n && m_valid && !ready_out;
            end

            if (!reset_n) begin
                if (count == 2)
                    reset_full++;
                flushed += count;
                head = 0;
                tail = 0;
                count = 0;
            end else begin
                fire = valid_in && s_ready;
                pop = m_valid && ready_out;

                if (count == 2)
                    full_hits++;
                if (stalled)
                    stalls++;
                if (fire && pop)
                    simultaneous++;

                // Retire before appending, including when the queue is full.
                if (pop) begin
                    head = 1 - head;
                    count--;
                    delivered++;
                end
                if (fire) begin
                    if (count >= 2)
                        $fatal(1, "Queue overflow");
                    queue[tail] = data_in;
                    tail = 1 - tail;
                    count++;
                    accepted++;
                end
            end

            clk = 1;
            #2;
            initialized = 1;

            if (!reset_n && (mid_valid !== 0 || m_valid !== 0))
                $fatal(1, "Reset did not flush both stages");

            if (stalled && (m_valid !== 1 || m_data !== held))
                $fatal(1, "Output changed under backpressure");

            if (accepted != delivered + flushed + count)
                $fatal(1, "Transaction conservation failure");

            clk = 0;
            #1;
            cycles++;
        end
    endtask

    initial begin : run
        bit fire, pending, ready_next, reset_next;
        reg [DATA_WIDTH-1:0] payload;
        reg [31:0] r;
        integer delivered_before;

        if ($value$plusargs("SEED=%d", seed)) begin end
        rng = 32'(seed) ^ 32'hA5967D31;
        if (rng == 0) rng = 1;

        step(0, 0, '0, 0, fire);

        // Two registered forward stages: no one-edge bypass.
        step(1, 1, DATA_WIDTH'(1), 0, fire);
        if (!fire || m_valid !== 0)
            $fatal(1, "Incorrect first-edge latency");
        step(1, 1, DATA_WIDTH'(2), 0, fire);
        if (!fire || m_valid !== 1)
            $fatal(1, "Incorrect second-edge latency");

        // Hold a compliant pending producer word while full.
        repeat (12)
            step(1, 1, DATA_WIDTH'(3), 0, fire);

        // Reset cancels stored and pending transactions.
        step(0, 1, DATA_WIDTH'(3), 0, fire);

        // Refill and check exactly one delivery per cycle.
        step(1, 1, DATA_WIDTH'(4), 1, fire);
        step(1, 1, DATA_WIDTH'(5), 1, fire);
        delivered_before = delivered;
        for (integer i = 0; i < 100; i++)
            step(1, 1, DATA_WIDTH'(i + 6), 1, fire);
        if (delivered - delivered_before != 100)
            $fatal(1, "Throughput bubble");

        pending = 0;
        payload = 0;
        for (integer i = 0; i < 6000; i++) begin
            if (!pending) begin
                r = random_word();
                if ((r % 100) < 75) begin
                    pending = 1;
                    payload = random_payload();
                end
            end
            r = random_word();
            ready_next = ((i % 251) < 40) ? 0 : ((r % 100) < 65);
            reset_next = ((i % 997) != 996);
            step(reset_next, pending, payload, ready_next, fire);
            if (!reset_next || fire)
                pending = 0;
        end

        repeat (6) begin
            step(1, pending, payload, 1, fire);
            if (fire) pending = 0;
        end

        if (pending || count != 0 || mid_valid !== 0 || m_valid !== 0)
            $fatal(1, "Final drain incomplete");
        if (stalls == 0 || simultaneous == 0 ||
            full_hits == 0 || reset_full == 0)
            $fatal(1, "Missing required integration events");

        $display("PASS: chain W=%0d seed=%0d cycles=%0d accepted=%0d delivered=%0d flushed=%0d stalls=%0d simultaneous=%0d full_hits=%0d reset_full=%0d",
                 DATA_WIDTH, seed, cycles, accepted, delivered, flushed,
                 stalls, simultaneous, full_hits, reset_full);
        $finish;
    end
endmodule
`default_nettype wire
