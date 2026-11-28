`default_nettype none

module skid_buffer_formal #(
    parameter integer DATA_WIDTH = 8,
    parameter integer CLEAR_DATA_ON_RESET = 0
);

    (* gclk *) wire clk;

    (* anyseq *) wire rst_n;
    (* anyseq *) wire in_valid;
    (* anyseq *) wire out_ready;
    (* anyseq *) wire [DATA_WIDTH-1:0] in_data;

    wire in_ready;
    wire out_valid;
    wire [DATA_WIDTH-1:0] out_data;

    skid_buffer #(
        .DATA_WIDTH(DATA_WIDTH),
        .CLEAR_DATA_ON_RESET(CLEAR_DATA_ON_RESET)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data)
    );

    reg past_valid = 1'b0;

    reg [1:0] model_count = 2'd0;
    reg [DATA_WIDTH-1:0] model_head = '0;
    reg [DATA_WIDTH-1:0] model_tail = '0;

    wire push = in_valid && in_ready;
    wire pop  = out_valid && out_ready;

    always @(posedge clk) begin
        past_valid <= 1'b1;

        // Force a reset on the first sampled clock edge.
        if (!past_valid)
            assume(!rst_n);

        // A compliant source must hold its pending beat.
        if (past_valid && rst_n && $past(rst_n) &&
            $past(in_valid && !in_ready)) begin

            assume(in_valid);
            assume(in_data == $past(in_data));
        end

        if (past_valid) begin

            // Independent control-model comparison.
            assert(model_count <= 2);

            assert(in_ready ==
                   (rst_n && model_count < 2));

            assert(out_valid ==
                   (rst_n && model_count != 0));


            // Check oldest outstanding transaction.
            if (rst_n && model_count != 0)
                assert(out_data == model_head);

            // A full skid buffer never accepts another beat.
            if (rst_n && model_count == 2)
                assert(!in_ready);

            // No output transfer from an empty buffer.
            if (rst_n && model_count == 0)
                assert(!out_valid);

            // Output must remain stable across a stall.
            if (rst_n && $past(rst_n) &&
                $past(out_valid && !out_ready)) begin

                assert(out_valid);
                assert(out_data == $past(out_data));
            end
        end


        // Reset-data option:
        // After a sampled synchronous reset, the head
        // register must contain zero when clearing is enabled.
        if (past_valid && CLEAR_DATA_ON_RESET &&
            !$past(rst_n)) begin
            assert(out_data == '0);
        end

        // Reset must suppress interface handshakes.
        if (!rst_n) begin
            assert(!in_ready);
            assert(!out_valid);
        end

        // Independent queue-state transitions.
        if (!rst_n) begin
            model_count <= 2'd0;

            if (CLEAR_DATA_ON_RESET) begin
                model_head <= '0;
                model_tail <= '0;
            end
        end
        else begin
            case ({push, pop})

                2'b00: begin
                end

                2'b10: begin
                    if (model_count == 0)
                        model_head <= in_data;
                    else if (model_count == 1)
                        model_tail <= in_data;

                    model_count <= model_count + 2'd1;
                end

                2'b01: begin
                    if (model_count == 2)
                        model_head <= model_tail;

                    model_count <= model_count - 2'd1;
                end

                2'b11: begin
                    model_head <= in_data;
                    // Occupancy remains one.
                end
            endcase
        end

        // Reachability targets.
        if (past_valid && rst_n) begin
            cover(model_count == 0);
            cover(model_count == 1);
            cover(model_count == 2);
            cover(push && pop);
            cover(model_count == 2 && in_valid && !in_ready);
            cover(out_valid && !out_ready);
        end
    end

endmodule

`default_nettype wire
