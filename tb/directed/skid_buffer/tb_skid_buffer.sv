`timescale 1ns/1ps
`default_nettype none

module tb_skid_buffer;

    parameter integer DATA_WIDTH = 32;
    parameter integer CLEAR_DATA_ON_RESET = 0;

    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg rst_n = 1'b0;
    reg in_valid = 1'b0;
    wire in_ready;
    reg [DATA_WIDTH-1:0] in_data = '0;

    wire out_valid;
    reg out_ready = 1'b0;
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

    // Independent two-entry reference queue.
    reg [DATA_WIDTH-1:0] expected [0:1];

    integer count = 0;
    integer rd_index = 0;
    integer wr_index = 0;

    integer accepted = 0;
    integer delivered = 0;
    integer cycles = 0;

    reg [31:0] rng = 32'hA536_291F;

    function [31:0] next_random(input [31:0] x);
        reg [31:0] y;
        begin
            y = x ^ (x << 13);
            y = y ^ (y >> 17);
            y = y ^ (y << 5);
            next_random = y;
        end
    endfunction

    task automatic step(
        input reg reset_active,
        input reg source_valid,
        input reg sink_ready,
        input reg [DATA_WIDTH-1:0] source_data
    );
        reg push;
        reg pop;
        reg expected_ready;
        reg expected_valid;
        begin
            @(negedge clk);

            rst_n = !reset_active;
            in_valid = source_valid;
            out_ready = sink_ready;
            in_data = source_data;

            #1;

            expected_ready = rst_n && (count < 2);
            expected_valid = rst_n && (count != 0);

            if (in_ready !== expected_ready) begin
                $fatal(1,
                    "in_ready mismatch cycle=%0d count=%0d",
                    cycles, count);
            end

            if (out_valid !== expected_valid) begin
                $fatal(1,
                    "out_valid mismatch cycle=%0d count=%0d",
                    cycles, count);
            end

            if (expected_valid &&
                out_data !== expected[rd_index]) begin
                $fatal(1,
                    "DATA mismatch cycle=%0d expected=%h got=%h",
                    cycles, expected[rd_index], out_data);
            end

            push = in_valid && in_ready;
            pop = out_valid && out_ready;

            @(posedge clk);

            if (reset_active) begin
                count = 0;
                rd_index = 0;
                wr_index = 0;
            end
            else begin
                // Remove the old head before inserting new data.
                if (pop) begin
                    rd_index = (rd_index + 1) % 2;
                    count = count - 1;
                    delivered = delivered + 1;
                end

                if (push) begin
                    expected[wr_index] = source_data;
                    wr_index = (wr_index + 1) % 2;
                    count = count + 1;
                    accepted = accepted + 1;
                end

                if (count < 0 || count > 2)
                    $fatal(1, "Reference queue overflow/underflow");
            end

            cycles = cycles + 1;
        end
    endtask

    integer i;

    initial begin
        $display(
          "SKID TEST WIDTH=%0d CLEAR_RESET=%0d",
          DATA_WIDTH, CLEAR_DATA_ON_RESET
        );

        // Establish a known synchronous reset state.
        step(1, 0, 0, '0);
        step(1, 1, 1, '1);

        // Empty -> one entry.
        step(0, 1, 0, 'h11);

        // Occupancy one -> two.
        step(0, 1, 0, 'h22);

        // Full with attempted write; no write accepted.
        step(0, 1, 0, 'h33);

        // Full with downstream read; new write is blocked.
        step(0, 1, 1, 'h44);

        // Simultaneous input/output at occupancy one.
        step(0, 1, 1, 'h55);
        step(0, 1, 1, 'h66);
        step(0, 1, 1, 'h77);

        // Drain completely.
        step(0, 0, 1, '0);
        step(0, 0, 1, '0);

        // Check empty behavior.
        step(0, 0, 1, '0);

        // Reset with pending traffic.
        step(0, 1, 0, 'hAA);
        step(0, 1, 0, 'hBB);
        step(1, 1, 1, 'hCC);
        step(0, 0, 1, '0);

        // Deterministic randomized ready/valid traffic.
        for (i = 0; i < 3000; i = i + 1) begin
            rng = next_random(rng);
            step(
                0,
                rng[0],
                rng[1],
                {DATA_WIDTH{1'b1}} ^ DATA_WIDTH'(rng)
            );
        end

        // Drain any remaining transactions.
        step(0, 0, 1, '0);
        step(0, 0, 1, '0);
        step(0, 0, 1, '0);

        if (count != 0)
            $fatal(1, "Queue failed to drain");

        $display(
          "PASS WIDTH=%0d CLEAR=%0d cycles=%0d accepted=%0d delivered=%0d",
          DATA_WIDTH, CLEAR_DATA_ON_RESET,
          cycles, accepted, delivered
        );

        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "Simulation timeout");
    end

endmodule

`default_nettype wire
