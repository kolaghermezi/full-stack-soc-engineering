`timescale 1ns/1ps

module tb_fifo_async_wave;
    localparam DEPTH = 16;

    reg wr_clk = 0;
    reg rd_clk = 0;

    always #5 wr_clk = ~wr_clk;       // 10 ns write period
    initial begin
        #0.25;
        forever #7 rd_clk = ~rd_clk; // 14 ns read period
    end

    reg wr_rst_n = 0, rd_rst_n = 0;
    reg in_valid = 0, out_ready = 0;
    reg [31:0] in_data = 0;

    wire in_ready, out_valid, full, empty;
    wire [31:0] out_data;

    fifo_async #(
        .DATA_WIDTH(32),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk), .wr_rst_n(wr_rst_n),
        .in_valid(in_valid), .in_ready(in_ready),
        .in_data(in_data), .full(full),
        .rd_clk(rd_clk), .rd_rst_n(rd_rst_n),
        .out_valid(out_valid), .out_ready(out_ready),
        .out_data(out_data), .empty(empty)
    );

    reg [31:0] expected [0:4095];
    integer writes = 0, reads = 0;
    integer mode = 0;
    reg blocked = 0;
    reg stalled = 0;
    reg [31:0] stalled_data = 0;

    // Track every accepted write.
    always @(posedge wr_clk) begin
        if (!wr_rst_n) begin
            writes = 0;
            blocked = 0;
        end else begin
            blocked = in_valid && !in_ready;

            if (in_valid && in_ready) begin
                if (writes >= 4096)
                    $fatal(1, "Scoreboard capacity exceeded");

                expected[writes] = in_data;
                writes = writes + 1;

                if (writes - reads > DEPTH)
                    $fatal(1, "FIFO capacity exceeded");
            end
        end
    end

    // Hold an offered transaction until it is accepted.
    always @(negedge wr_clk) begin
        if (!wr_rst_n) begin
            in_valid = 0;
            in_data = 0;
        end else if (!blocked) begin
            in_valid = (mode == 1 && writes < DEPTH) || mode == 3;
            in_data = 32'hA000_0000 + writes;
        end
    end

    // Consumer stalls during filling, then accepts continuously.
    always @(negedge rd_clk) begin
        out_ready = rd_rst_n && (mode == 2 || mode == 3);
    end

    // Check ordering, payloads, and stability under backpressure.
    always @(posedge rd_clk) begin
        if (!rd_rst_n) begin
            reads = 0;
            stalled = 0;
        end else begin
            if (stalled &&
                (!out_valid || out_data !== stalled_data))
                $fatal(1, "Stalled output changed");

            if (out_valid && out_ready) begin
                if (reads >= writes)
                    $fatal(1, "Read without an accepted write");

                if (out_data !== expected[reads])
                    $fatal(1, "Payload mismatch at word %0d", reads);

                reads = reads + 1;
            end

            stalled = out_valid && !out_ready;
            stalled_data = out_data;
        end
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_fifo_async_wave);

        // Coordinated reset, sampled by both clocks.
        repeat (3) @(negedge wr_clk);
        repeat (3) @(negedge rd_clk);
        #1;
        wr_rst_n = 1;
        rd_rst_n = 1;

        // Fill while the consumer is stalled.
        mode = 1;
        wait (writes == DEPTH);
        repeat (5) @(negedge wr_clk);

        if (!full)
            $fatal(1, "FIFO did not report full");

        // Stop producing and drain.
        mode = 2;
        wait (reads == DEPTH);
        repeat (5) @(negedge rd_clk);

        if (!empty)
            $fatal(1, "FIFO did not report empty");

        // Continuous traffic across multiple pointer wraps.
        mode = 3;
        repeat (60) @(negedge wr_clk);

        // Finish any pending input and drain remaining words.
        mode = 2;
        wait (!in_valid);
        wait (reads == writes);
        repeat (5) @(negedge rd_clk);

        if (!empty)
            $fatal(1, "Final drain failed");

        $display("PASS: writes=%0d reads=%0d", writes, reads);
        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "Simulation timeout");
    end
endmodule
