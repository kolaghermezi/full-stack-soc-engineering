`default_nettype none

module register_slice_formal #(
    parameter int unsigned DATA_WIDTH = 32
) (
    input wire clk,
    input wire rst_n,
    input wire [DATA_WIDTH-1:0] s_data,
    input wire s_valid,
    input wire m_ready
);

    wire [DATA_WIDTH-1:0] m_data;
    wire m_valid;
    wire s_ready;

    register_slice #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .s_data(s_data),
        .s_valid(s_valid),
        .s_ready(s_ready),
        .m_data(m_data),
        .m_valid(m_valid),
        .m_ready(m_ready)
    );

    // Independent one-entry reference model.
    reg model_valid = 1'b0;
    reg [DATA_WIDTH-1:0] model_data;

    reg initialized = 1'b0;

    // Previous sampled output stall, for stability checks.
    reg previous_stall = 1'b0;
    reg [DATA_WIDTH-1:0] previous_data;

    wire expected_ready = !model_valid || m_ready;

    always @(posedge clk) begin

        // Establish the synchronous-reset initial condition.
        if (!initialized)
            assume (!rst_n);

        if (initialized) begin

            // Occupancy equivalence.
            assert (m_valid == model_valid);

            // Backpressure/ready correctness.
            assert (s_ready == expected_ready);

            // Data integrity whenever occupied.
            if (model_valid)
                assert (m_data == model_data);

            // A previously stalled transaction must remain
            // unchanged unless this edge is a reset edge.
            if (previous_stall && rst_n) begin
                assert (m_valid);
                assert (m_data == previous_data);
            end
        end

        // Update independent reference model.
        if (!rst_n) begin
            model_valid <= 1'b0;
        end else if (expected_ready) begin
            model_valid <= s_valid;

            if (s_valid)
                model_data <= s_data;
        end

        previous_stall <=
            initialized && rst_n && m_valid && !m_ready;

        previous_data <= m_data;

        initialized <= 1'b1;
    end

endmodule

`default_nettype wire
