`default_nettype none

module register_slice #(
    parameter int unsigned DATA_WIDTH = 32
) (
    input  logic                  clk,
    input  logic                  rst_n,

    // Upstream ready/valid interface
    input  logic [DATA_WIDTH-1:0] s_data,
    input  logic                  s_valid,
    output logic                  s_ready,

    // Downstream ready/valid interface
    output logic [DATA_WIDTH-1:0] m_data,
    output logic                  m_valid,
    input  logic                  m_ready
);

    // One-entry elastic storage
    logic [DATA_WIDTH-1:0] data_q;
    logic                  valid_q;

    // Accept a new transaction when:
    //   1. the register is empty, or
    //   2. its current transaction can be consumed.
    assign s_ready = !valid_q || m_ready;

    assign m_valid = valid_q;
    assign m_data  = data_q;

    // Synchronous active-low reset.
    always_ff @(posedge clk) begin
        if (!rst_n) begin
            valid_q <= 1'b0;
        end else if (s_ready) begin
            valid_q <= s_valid;

            if (s_valid) begin
                data_q <= s_data;
            end
        end
    end

endmodule

`default_nettype wire
