`timescale 1ns/1ps
`default_nettype none

module tb_register_slice #(
    parameter int unsigned DATA_WIDTH = 32
);

    logic clk;
    logic rst_n;

    logic [DATA_WIDTH-1:0] s_data;
    logic                  s_valid;
    wire                   s_ready;

    wire [DATA_WIDTH-1:0]   m_data;
    wire                   m_valid;
    logic                  m_ready;

    logic [DATA_WIDTH-1:0] ref_data;
    logic                  ref_valid;

    // Set after the first synchronous reset clock edge.
    bit reset_initialized = 1'b0;

    int unsigned cycles;
    int unsigned accepted;
    int unsigned delivered;
    int unsigned stalls;
    int unsigned resets;

    register_slice #(
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .s_data  (s_data),
        .s_valid (s_valid),
        .s_ready (s_ready),
        .m_data  (m_data),
        .m_valid (m_valid),
        .m_ready (m_ready)
    );

    task automatic check_outputs;
        logic expected_ready;

        expected_ready = !ref_valid || m_ready;

        if (s_ready !== expected_ready) begin
            $fatal(1,
                "READY mismatch W=%0d cycle=%0d got=%b expected=%b",
                DATA_WIDTH, cycles, s_ready, expected_ready);
        end

        if (m_valid !== ref_valid) begin
            $fatal(1,
                "VALID mismatch W=%0d cycle=%0d got=%b expected=%b",
                DATA_WIDTH, cycles, m_valid, ref_valid);
        end

        if (ref_valid && m_data !== ref_data) begin
            $fatal(1,
                "DATA mismatch W=%0d cycle=%0d got=%h expected=%h",
                DATA_WIDTH, cycles, m_data, ref_data);
        end
    endtask

    task automatic step(
        input logic reset_n,
        input logic input_valid,
        input logic [DATA_WIDTH-1:0] input_data,
        input logic output_ready
    );
        logic expected_ready;
        logic next_valid;
        logic [DATA_WIDTH-1:0] next_data;

        // Drive all inputs while the clock is low.
        clk     = 1'b0;
        rst_n   = reset_n;
        s_valid = input_valid;
        s_data  = input_data;
        m_ready = output_ready;

        #2;

        // The DUT is uninitialized until its first reset edge.
        if (reset_initialized)
            check_outputs();

        expected_ready = !ref_valid || output_ready;

        next_valid = ref_valid;
        next_data  = ref_data;

        if (!reset_n) begin
            next_valid = 1'b0;
            resets++;
        end else begin

            if (input_valid && expected_ready)
                accepted++;

            if (ref_valid && output_ready)
                delivered++;

            if (ref_valid && !output_ready)
                stalls++;

            if (expected_ready) begin
                next_valid = input_valid;

                if (input_valid)
                    next_data = input_data;
            end
        end

        // Clock edge: DUT and reference model advance.
        clk = 1'b1;

        if (!reset_n)
            reset_initialized = 1'b1;

        ref_valid = next_valid;
        ref_data  = next_data;

        #2;

        // Check the post-edge state against the reference.
        check_outputs();

        clk = 1'b0;
        #1;

        cycles++;
    endtask

    initial begin
        clk       = 1'b0;
        rst_n     = 1'b0;
        s_valid   = 1'b0;
        s_data    = '0;
        m_ready   = 1'b0;

        ref_valid = 1'b0;
        ref_data  = '0;

        cycles    = 0;
        accepted  = 0;
        delivered = 0;
        stalls    = 0;
        resets    = 0;

        $display("===== DIRECTED REGISTER SLICE W=%0d =====",
                 DATA_WIDTH);

        // 1. Reset and empty-stage behavior.
        step(0, 0, '0, 0);
        step(1, 0, '0, 0);
        step(1, 0, '0, 1);

        // 2. Fill the stage while downstream is stalled.
        step(1, 1, DATA_WIDTH'('hA5), 0);

        // 3. Apply changing upstream traffic while full.
        //    No new transaction may be accepted.
        step(1, 1, DATA_WIDTH'('h11), 0);
        step(1, 1, DATA_WIDTH'('h22), 0);
        step(1, 0, DATA_WIDTH'('h33), 0);
        step(1, 1, DATA_WIDTH'('h44), 0);

        // 4. Simultaneous delivery and replacement.
        step(1, 1, DATA_WIDTH'('h5A), 1);

        // 5. Drain the replacement transaction.
        step(1, 0, '0, 1);
        step(1, 0, '0, 1);

        // 6. Sustained throughput: one transfer per cycle
        //    after the initial filling cycle.
        for (int i = 0; i < 120; i++) begin
            step(1, 1, DATA_WIDTH'(i ^ 'hC3), 1);
        end

        // Drain final transaction.
        step(1, 0, '0, 1);
        step(1, 0, '0, 1);

        // 7. Fill, stall, then reset while occupied.
        step(1, 1, DATA_WIDTH'('hDE), 0);
        step(1, 1, DATA_WIDTH'('hAD), 0);
        step(0, 1, DATA_WIDTH'('hBE), 0);

        // Reset must flush the stored transaction.
        step(1, 0, '0, 1);

        // 8. Recovery after reset.
        step(1, 1, DATA_WIDTH'('hEF), 0);
        step(1, 0, '0, 1);
        step(1, 0, '0, 1);

        if (ref_valid !== 1'b0)
            $fatal(1, "Reference model not empty at test end");

        if (stalls == 0 || accepted == 0 || delivered == 0)
            $fatal(1, "Directed test did not exercise required traffic");

        $display(
            "PASS: DATA_WIDTH=%0d cycles=%0d accepted=%0d delivered=%0d stalls=%0d resets=%0d",
            DATA_WIDTH, cycles, accepted, delivered, stalls, resets
        );

        $finish;
    end

endmodule

`default_nettype wire
