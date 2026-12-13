`timescale 1ns/1ps

module tb_rr_arbiter_wave;
    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg [3:0] req = 0;
    reg advance = 0;

    wire [3:0] grant;
    wire grant_valid;

    rr_arbiter #(.NUM_REQ(4)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .req(req),
        .advance(advance),
        .grant(grant),
        .grant_valid(grant_valid)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_rr_arbiter_wave);

        // Sample synchronous reset.
        repeat (3) @(negedge clk);
        rst_n = 1;

        // All requesters active; hold priority.
        req = 4'b1111;
        advance = 0;
        repeat (3) @(negedge clk);

        // Accept grants and rotate through all requesters.
        advance = 1;
        repeat (8) @(negedge clk);

        // Only requesters 1 and 3 compete.
        req = 4'b1010;
        repeat (6) @(negedge clk);

        // No requests: grant is zero and pointer holds.
        req = 4'b0000;
        repeat (2) @(negedge clk);

        // Single requester; hold, then accept.
        req = 4'b0100;
        advance = 0;
        repeat (3) @(negedge clk);

        advance = 1;
        repeat (2) @(negedge clk);

        req = 0;
        repeat (2) @(negedge clk);

        $display("Waveform simulation complete.");
        $finish;
    end
endmodule
