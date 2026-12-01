`timescale 1ns/1ps
`default_nettype none

module rr_arbiter #(
    parameter int unsigned NUM_REQ = 4
) (
    input  wire               clk,
    input  wire               rst_n,

    input  wire [NUM_REQ-1:0] req,
    input  wire               advance,

    output logic [NUM_REQ-1:0] grant,
    output logic              grant_valid
);

    localparam int unsigned PTR_W =
        (NUM_REQ > 1) ? $clog2(NUM_REQ) : 1;

    logic [PTR_W-1:0] priority_ptr;
    logic [PTR_W-1:0] winner_idx;

    wire [NUM_REQ-1:0] eligible;
    wire [NUM_REQ-1:0] first_eligible;
    wire [NUM_REQ-1:0] first_any;

    wire has_eligible;

    // Eligibility is calculated independently
    // for each requester.
    //
    // eligible[i] = req[i] && (i >= priority_ptr)

    for (genvar g = 0; g < NUM_REQ; g++) begin : gen_priority

        assign eligible[g] =
            req[g] && (priority_ptr <= PTR_W'(g));

        if (g == 0) begin : gen_first

            assign first_eligible[g] = eligible[g];
            assign first_any[g]      = req[g];

        end
        else begin : gen_remaining

            // Fixed-priority selection using
            // parallel prefix-reduction expressions.
            //
            // The lowest-index active requester wins.

            assign first_eligible[g] =
                eligible[g] && !(|eligible[g-1:0]);

            assign first_any[g] =
                req[g] && !(|req[g-1:0]);

        end
    end

    assign has_eligible = |eligible;

    // Prefer requests at or above the pointer.
    // Otherwise wrap around to the first requester.

    always_comb begin
        if (has_eligible)
            grant = first_eligible;
        else
            grant = first_any;
    end

    // Grant validity does not need to wait
    // for winner-selection logic.

    assign grant_valid = |req;

    // Encode the one-hot grant into a binary index.

    always_comb begin
        winner_idx = '0;

        for (int unsigned i = 0; i < NUM_REQ; i++) begin
            winner_idx =
                winner_idx |
                (grant[i] ? PTR_W'(i) : '0);
        end
    end

    // Preserve the original state-update contract.
    //
    // Reset: synchronous, active-low.
    // Advancement: accepted grants only.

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
