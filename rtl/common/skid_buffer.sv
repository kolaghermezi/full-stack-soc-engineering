`default_nettype none

module skid_buffer #(
    parameter int unsigned DATA_WIDTH = 32,
    parameter bit CLEAR_DATA_ON_RESET = 1'b0
) (
    input  logic                  clk,
    input  logic                  rst_n,

    input  logic                  in_valid,
    output logic                  in_ready,
    input  logic [DATA_WIDTH-1:0] in_data,

    output logic                  out_valid,
    input  logic                  out_ready,
    output logic [DATA_WIDTH-1:0] out_data
);

    // Two entries:
    //   head_data = oldest pending transaction
    //   skid_data = next pending transaction
    //
    // occupancy:
    //   0 = empty
    //   1 = head occupied
    //   2 = both entries occupied

    logic [DATA_WIDTH-1:0] head_data;
    logic [DATA_WIDTH-1:0] skid_data;
    logic [1:0] occupancy;

    logic write_fire;
    logic read_fire;

    // No combinational out_ready -> in_ready path.
    // Suppress handshakes while synchronous reset is asserted.
    always_comb begin
        in_ready  = rst_n && (occupancy < 2);
        out_valid = rst_n && (occupancy != 0);
        out_data  = head_data;
    end

    assign write_fire = in_valid  && in_ready;
    assign read_fire  = out_valid && out_ready;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            occupancy <= 2'd0;

            if (CLEAR_DATA_ON_RESET) begin
                head_data <= '0;
                skid_data <= '0;
            end
        end
        else begin
            unique case ({write_fire, read_fire})

                // Neither side transfers.
                2'b00: begin
                    // State and data remain unchanged.
                end

                // Accept one transaction.
                2'b10: begin
                    if (occupancy == 2'd0) begin
                        head_data <= in_data;
                    end
                    else if (occupancy == 2'd1) begin
                        skid_data <= in_data;
                    end

                    occupancy <= occupancy + 2'd1;
                end

                // Retire one transaction.
                2'b01: begin
                    if (occupancy == 2'd2) begin
                        head_data <= skid_data;
                    end

                    occupancy <= occupancy - 2'd1;
                end

                // Simultaneous input and output transfers.
                //
                // Since in_ready is low at occupancy == 2,
                // simultaneous transfers are possible only
                // when occupancy == 1.
                2'b11: begin
                    head_data <= in_data;
                    // Occupancy remains at one.
                end

                default: begin
                    // Unreachable for a 2-bit handshake vector.
                end
            endcase
        end
    end

endmodule

`default_nettype wire
