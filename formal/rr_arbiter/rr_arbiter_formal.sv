`default_nettype none

module rr_arbiter_formal #(
    parameter int unsigned NUM_REQ = 4
) (
    input wire clk,
    input wire rst_n,
    input wire [NUM_REQ-1:0] req,
    input wire advance
);

    localparam int unsigned PTR_W =
        (NUM_REQ > 1) ? $clog2(NUM_REQ) : 1;

    wire [NUM_REQ-1:0] grant;
    wire grant_valid;

    logic [PTR_W-1:0] ref_ptr;
    logic [PTR_W-1:0] ref_winner;

    logic [NUM_REQ-1:0] ref_grant;
    logic ref_valid;

    logic f_past_valid = 1'b0;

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

    // Independent reference using circular distance.
    // Uses only constant-index request-bit accesses.
    always_comb begin : reference_model
        integer distance;
        integer best_distance;

        ref_grant     = '0;
        ref_valid     = 1'b0;
        ref_winner    = '0;
        distance      = 0;
        best_distance = NUM_REQ;

        for (integer i = 0; i < NUM_REQ; i++) begin
            if (i >= int'(ref_ptr))
                distance = i - int'(ref_ptr);
            else
                distance = i + NUM_REQ - int'(ref_ptr);

            if (req[i] && distance < best_distance) begin
                ref_grant     = '0;
                ref_grant[i]  = 1'b1;
                ref_valid     = 1'b1;
                ref_winner    = PTR_W'(i);
                best_distance = distance;
            end
        end
    end

    always @(posedge clk) begin

        // Require reset on the first formal clock.
        if (!f_past_valid)
            assume (!rst_n);

        f_past_valid <= 1'b1;

        // Reference state transition.
        if (!rst_n) begin
            ref_ptr <= '0;
        end
        else if (ref_valid && advance) begin
            if (ref_winner == PTR_W'(NUM_REQ - 1))
                ref_ptr <= '0;
            else
                ref_ptr <= ref_winner + 1'b1;
        end

        // Assertions become active after initial reset.
        if (f_past_valid) begin

            // At most one requester receives a grant.
            assert ($onehot0(grant));

            // No grant without an active request.
            assert ((grant & ~req) == '0);

            // Grant validity corresponds to requests.
            assert (grant_valid == (|req));

            // Full behavioral equivalence to reference.
            assert (grant == ref_grant);
            assert (grant_valid == ref_valid);

        end
    end

endmodule

`default_nettype wire
