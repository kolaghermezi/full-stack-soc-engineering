`default_nettype none

module multiplier_formal #(
    parameter integer DATA_WIDTH = 8
) (
    input wire clk,
    input wire rst_n,
    input wire in_valid,
    input wire [DATA_WIDTH-1:0] a,
    input wire [DATA_WIDTH-1:0] b
);
    localparam integer PW = 2 * DATA_WIDTH;
    wire out_valid;
    wire [PW-1:0] product;

    pipelined_multiplier #(.DATA_WIDTH(DATA_WIDTH)) dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .a(a), .b(b),
        .out_valid(out_valid), .product(product)
    );

    // Full-product oracle, independent of the DUT's operand split.
    function automatic [PW-1:0] full_product(
        input reg [DATA_WIDTH-1:0] av,
        input reg [DATA_WIDTH-1:0] bv
    );
        reg [PW-1:0] result;
        reg [PW-1:0] extended_a;
        begin
            result = 0;
            extended_a = {{DATA_WIDTH{1'b0}}, av};
            for (integer i = 0; i < DATA_WIDTH; i++)
                if (bv[i])
                    result = result + (extended_a << i);
            full_product = result;
        end
    endfunction

    reg initialized = 0;
    reg ref_valid_0 = 0, ref_valid_1 = 0;
    reg [PW-1:0] ref_product_0, ref_product_1;
    reg previous_reset = 1;
    reg [2:0] valid_run = 0;
    reg saw_busy_reset = 0;

    always @(posedge clk) begin
        // Only environmental restriction: establish reset initially.
        if (!initialized)
            assume (!rst_n);

        // Sample before this edge's nonblocking updates.
        if (initialized) begin
            assert (out_valid == ref_valid_1);
            if (ref_valid_1)
                assert (product == ref_product_1);

            if (previous_reset)
                assert (!out_valid);
        end

        if (!rst_n) begin
            ref_valid_0 <= 0;
            ref_valid_1 <= 0;
            valid_run <= 0;
            if (initialized && ref_valid_0 && ref_valid_1)
                saw_busy_reset <= 1;
        end else begin
            ref_valid_0 <= in_valid;
            ref_valid_1 <= ref_valid_0;

            if (in_valid)
                ref_product_0 <= full_product(a, b);
            if (ref_valid_0)
                ref_product_1 <= ref_product_0;

            if (out_valid) begin
                if (valid_run != 7)
                    valid_run <= valid_run + 1'b1;
            end else
                valid_run <= 0;
        end

        if (initialized) begin
            // Valid result, including the largest unsigned product.
            cover (rst_n && out_valid);
            cover (rst_n && out_valid &&
                   product == full_product({DATA_WIDTH{1'b1}},
                                           {DATA_WIDTH{1'b1}}));

            // Sustained output, a valid-to-bubble boundary, busy reset,
            // and successful output after a busy reset.
            cover (rst_n && valid_run >= 3);
            cover (rst_n && ref_valid_1 && !ref_valid_0);
            cover (!rst_n && ref_valid_0 && ref_valid_1);
            cover (rst_n && saw_busy_reset && out_valid);
        end

        previous_reset <= !rst_n;
        initialized <= 1;
    end
endmodule

`default_nettype wire
