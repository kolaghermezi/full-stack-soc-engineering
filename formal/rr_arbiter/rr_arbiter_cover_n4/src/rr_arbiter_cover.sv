`default_nettype none

module rr_arbiter_cover #(
    parameter int unsigned NUM_REQ = 4
) (
    input wire clk,
    input wire rst_n,
    input wire [NUM_REQ-1:0] req,
    input wire advance
);

    localparam int unsigned CW =
        (NUM_REQ > 1) ? $clog2(NUM_REQ + 2) : 2;

    wire [NUM_REQ-1:0] grant;
    wire grant_valid;

    logic f_past_valid = 1'b0;

    logic [CW-1:0] rotation_count;
    logic rotation_complete;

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

    always @(posedge clk) begin

        if (!f_past_valid)
            assume (!rst_n);

        f_past_valid <= 1'b1;

        if (!rst_n) begin
            rotation_count <= '0;
            rotation_complete <= 1'b0;
        end
        else begin

            // Track consecutive full-contention accepted grants.
            if ((&req) && advance && grant_valid) begin
                if (rotation_count == CW'(NUM_REQ))
                    rotation_count <= '0;
                else
                    rotation_count <= rotation_count + 1'b1;

                if (rotation_count == CW'(NUM_REQ))
                    rotation_complete <= 1'b1;
            end
            else begin
                rotation_count <= '0;
            end

        end

        if (f_past_valid && rst_n) begin

            // Full contention with an accepted grant.
            cover ((&req) && advance && grant_valid);

            // A valid grant is stalled.
            cover (grant_valid && !advance);

            // Final requester wins an accepted grant.
            cover (grant[NUM_REQ-1] && advance);

            // Complete a full contention sequence.
            cover (rotation_complete);

        end

    end

endmodule

`default_nettype wire
