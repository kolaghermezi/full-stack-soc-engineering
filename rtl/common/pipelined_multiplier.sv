`default_nettype none

module pipelined_multiplier #(
    parameter int unsigned DATA_WIDTH = 16
) (
    input  logic                      clk,
    input  logic                      rst_n,
    input  logic                      in_valid,
    input  logic [DATA_WIDTH-1:0]     a,
    input  logic [DATA_WIDTH-1:0]     b,
    output logic                      out_valid,
    output logic [2*DATA_WIDTH-1:0]   product
);
    // Legal configuration: DATA_WIDTH >= 1.
    localparam int unsigned PRODUCT_WIDTH = 2 * DATA_WIDTH;
    localparam int unsigned LOW_BITS =
        (DATA_WIDTH / 2) + (DATA_WIDTH % 2);

    logic [PRODUCT_WIDTH-1:0] a_extended;
    logic [PRODUCT_WIDTH-1:0] b_low_extended;
    logic [PRODUCT_WIDTH-1:0] b_high_extended;

    logic [PRODUCT_WIDTH-1:0] partial_low_q;
    logic [PRODUCT_WIDTH-1:0] partial_high_q;
    logic                    partial_valid_q;

    // All arithmetic operands are explicitly unsigned and full width.
    assign a_extended =
        {{DATA_WIDTH{1'b0}}, a};

    assign b_low_extended =
        {{(PRODUCT_WIDTH-LOW_BITS){1'b0}}, b[LOW_BITS-1:0]};

    // Also valid at DATA_WIDTH=1: the high contribution is zero.
    assign b_high_extended =
        {{DATA_WIDTH{1'b0}}, (b >> LOW_BITS)};

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            partial_valid_q <= 1'b0;
            out_valid       <= 1'b0;
        end else begin
            // Stage 1: parallel partial products.
            partial_valid_q <= in_valid;
            if (in_valid) begin
                partial_low_q  <= a_extended * b_low_extended;
                partial_high_q <= a_extended * b_high_extended;
            end

            // Stage 2: reconstruct the full unsigned product.
            out_valid <= partial_valid_q;
            if (partial_valid_q) begin
                product <= partial_low_q
                         + (partial_high_q << LOW_BITS);
            end
        end
    end
endmodule

`default_nettype wire
