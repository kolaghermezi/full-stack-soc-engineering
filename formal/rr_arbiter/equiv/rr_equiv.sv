`default_nettype none

module rr_equiv #(
    parameter int unsigned NUM_REQ = 4
) (
    input wire clk,
    input wire rst_n,
    input wire [NUM_REQ-1:0] req,
    input wire advance
);

    wire [NUM_REQ-1:0] grant_c0;
    wire [NUM_REQ-1:0] grant_c1;
    wire valid_c0;
    wire valid_c1;

    logic f_past_valid = 1'b0;

    rr_arbiter_c0 #(.NUM_REQ(NUM_REQ)) old_dut (
        .clk(clk),
        .rst_n(rst_n),
        .req(req),
        .advance(advance),
        .grant(grant_c0),
        .grant_valid(valid_c0)
    );

    rr_arbiter #(.NUM_REQ(NUM_REQ)) new_dut (
        .clk(clk),
        .rst_n(rst_n),
        .req(req),
        .advance(advance),
        .grant(grant_c1),
        .grant_valid(valid_c1)
    );

    always @(posedge clk) begin
        if (!f_past_valid)
            assume (!rst_n);

        f_past_valid <= 1'b1;

        if (f_past_valid) begin
            assert (grant_c0 == grant_c1);
            assert (valid_c0 == valid_c1);
        end
    end

endmodule

`default_nettype wire
