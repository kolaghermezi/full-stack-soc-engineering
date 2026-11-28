module skid_buffer_equiv #(
    parameter integer CLEAR = 0
) (
    input wire clk,
    input wire rst_n,
    input wire in_valid,
    input wire out_ready,
    input wire [127:0] in_data
);

    wire gold_in_ready, gold_out_valid;
    wire gate_in_ready, gate_out_valid;
    wire [127:0] gold_out_data, gate_out_data;

    skid_buffer_gold gold (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_ready(gold_in_ready),
        .in_data(in_data),
        .out_valid(gold_out_valid),
        .out_ready(out_ready),
        .out_data(gold_out_data)
    );

    skid_buffer_gate gate_impl (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_ready(gate_in_ready),
        .in_data(in_data),
        .out_valid(gate_out_valid),
        .out_ready(out_ready),
        .out_data(gate_out_data)
    );

    reg reset_done = 1'b0;

    always @(posedge clk) begin
        if (!reset_done)
            assume (!rst_n);

        if (reset_done) begin
            assert (gold_in_ready == gate_in_ready);
            assert (gold_out_valid == gate_out_valid);

            if (CLEAR != 0 || gold_out_valid)
                assert (gold_out_data == gate_out_data);
        end

        reset_done <= 1'b1;
    end

endmodule
