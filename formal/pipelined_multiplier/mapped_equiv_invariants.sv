`default_nettype none

module mapped_equiv_smt #(
    parameter integer DATA_WIDTH = 8
) (
    input wire clk,
    input wire rst_n,
    input wire in_valid,
    input wire [DATA_WIDTH-1:0] a,
    input wire [DATA_WIDTH-1:0] b
);
    wire gold_valid, gate_valid;
    wire [2*DATA_WIDTH-1:0] gold_product, gate_product;

    // Both modules are prepared at the selected width in the .sby script.
    gold reference_design (
        .clk(clk), .rst_n(rst_n), .in_valid(in_valid),
        .a(a), .b(b), .out_valid(gold_valid), .product(gold_product),
        .partial_valid_q(gold_partial_valid),
        .partial_low_q(gold_low),
        .partial_high_q(gold_high)
    );

    gate mapped_design (
        .clk(clk), .rst_n(rst_n), .in_valid(in_valid),
        .a(a), .b(b), .out_valid(gate_valid), .product(gate_product),
        .partial_valid_q(gate_partial_valid),
        .partial_low_q(gate_low),
        .partial_high_q(gate_high)
    );

    wire gold_partial_valid, gate_partial_valid;
    wire [2*DATA_WIDTH-1:0] gold_low, gold_high;
    wire [2*DATA_WIDTH-1:0] gate_low, gate_high;

    reg initialized = 0;

    always @(posedge clk) begin
        if (!initialized)
            assume (!rst_n);

        if (initialized) begin
            assert (gold_partial_valid == gate_partial_valid);
            if (gold_partial_valid) begin
                assert (gold_low == gate_low);
                assert (gold_high == gate_high);
            end
            assert (gold_valid == gate_valid);
            if (gold_valid)
                assert (gold_product == gate_product);
        end

        initialized <= 1;
    end
endmodule

`default_nettype wire
