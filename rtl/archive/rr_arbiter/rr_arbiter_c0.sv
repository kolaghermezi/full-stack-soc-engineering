`timescale 1ns/1ps
`default_nettype none

module rr_arbiter_c0 #(
    parameter int unsigned NUM_REQ = 4
) (
    input  wire                clk,
    input  wire                rst_n,

    input  wire [NUM_REQ-1:0]  req,
    input  wire                advance,

    output logic [NUM_REQ-1:0] grant,
    output logic               grant_valid
);

    localparam int unsigned PTR_W =
        (NUM_REQ > 1) ? $clog2(NUM_REQ) : 1;

    logic [PTR_W-1:0] priority_ptr;
    logic [PTR_W-1:0] winner_idx;

    // Combinational rotating-priority selection.
    //
    // Pass 1: Search from priority_ptr through NUM_REQ-1.
    // Pass 2: Wrap around and search from 0 through
    //         priority_ptr-1.
    //
    // At most one grant is selected.

    always_comb begin
        grant       = '0;
        grant_valid = 1'b0;
        winner_idx  = '0;

        // First priority region.
        for (int unsigned i = 0; i < NUM_REQ; i++) begin
            if (!grant_valid &&
                (i >= priority_ptr) &&
                req[i]) begin

                grant[i]    = 1'b1;
                grant_valid = 1'b1;
                winner_idx  = PTR_W'(i);
            end
        end

        // Wrapped priority region.
        for (int unsigned i = 0; i < NUM_REQ; i++) begin
            if (!grant_valid &&
                (i < priority_ptr) &&
                req[i]) begin

                grant[i]    = 1'b1;
                grant_valid = 1'b1;
                winner_idx  = PTR_W'(i);
            end
        end
    end

    // Priority-pointer state update.
    //
    // The pointer advances only after an accepted grant.
    // Reset initializes priority to requester zero.

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            priority_ptr <= '0;
        end
        else if (grant_valid && advance) begin
            if (winner_idx == PTR_W'(NUM_REQ - 1))
                priority_ptr <= '0;
            else
                priority_ptr <= winner_idx + 1'b1;
        end
    end

endmodule

`default_nettype wire
