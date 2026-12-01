`default_nettype none

module rr_arbiter_fairness #(
    parameter int unsigned NUM_REQ = 4
) (
    input wire clk,
    input wire rst_n,
    input wire [NUM_REQ-1:0] req,
    input wire advance
);

    localparam int unsigned CW =
        (NUM_REQ > 1) ? $clog2(NUM_REQ + 1) : 1;

    wire [NUM_REQ-1:0] grant;
    wire grant_valid;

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

    always @(posedge clk) begin
        if (!f_past_valid)
            assume (!rst_n);

        f_past_valid <= 1'b1;
    end

    // One independent waiting counter per requester.
    for (genvar g = 0; g < NUM_REQ; g++) begin : fairness

        logic [CW-1:0] missed;

        always @(posedge clk) begin
            if (!rst_n) begin
                missed <= '0;
            end
            else if (!req[g]) begin
                // Requester is no longer continuously waiting.
                missed <= '0;
            end
            else if (advance && grant[g]) begin
                // Requester has been serviced.
                missed <= '0;
            end
            else if (advance && grant_valid) begin
                // Another requester was serviced.
                missed <= missed + 1'b1;
            end

            if (f_past_valid && rst_n) begin
                assert (missed < CW'(NUM_REQ));

                // After N-1 other accepted grants, this
                // requester must win the next accepted grant.
                if (req[g] && advance && grant_valid &&
                    missed == CW'(NUM_REQ - 1)) begin
                    assert (grant[g]);
                end
            end
        end

    end

endmodule

`default_nettype wire
