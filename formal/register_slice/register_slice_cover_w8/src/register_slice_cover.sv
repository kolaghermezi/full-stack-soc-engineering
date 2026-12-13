`default_nettype none

module register_slice_cover #(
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

    reg initialized = 1'b0;

    reg [2:0] stall_count = 3'd0;

    reg previous_occupied = 1'b0;
    reg previous_drain = 1'b0;

    always @(posedge clk) begin

        // Require an initial synchronous reset edge.
        if (!initialized)
            assume (!rst_n);

        initialized <= 1'b1;

        if (!rst_n) begin
            stall_count <= 3'd0;
            previous_occupied <= 1'b0;
            previous_drain <= 1'b0;
        end else begin

            previous_occupied <= m_valid;
            previous_drain <= m_valid && m_ready && !s_valid;

            if (m_valid && !m_ready) begin
                if (stall_count != 3'd7)
                    stall_count <= stall_count + 1'b1;
            end else begin
                stall_count <= 3'd0;
            end
        end

        if (initialized) begin

            // C1: Accept into an empty stage.
            cover (
                rst_n &&
                !m_valid &&
                s_valid &&
                s_ready
            );

            // C2: At least three successive stalled samples.
            cover (
                rst_n &&
                m_valid &&
                !m_ready &&
                stall_count >= 3
            );

            // C3: Consume old data and accept new data.
            cover (
                rst_n &&
                m_valid &&
                m_ready &&
                s_valid &&
                s_ready
            );

            // C4: Drain an occupied stage into empty.
            cover (
                rst_n &&
                previous_drain &&
                previous_occupied &&
                !m_valid
            );

            // C5: Assert reset while a transaction is stored.
            cover (
                !rst_n &&
                m_valid
            );

        end
    end

endmodule

`default_nettype wire
