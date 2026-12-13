`timescale 1ns/1ps

module tb_register_slice_wave;
    reg clk = 0;
    always #5 clk = ~clk;  // 10 ns period

    reg rst_n = 0;
    reg [31:0] s_data = 0;
    reg s_valid = 0;
    wire s_ready;

    wire [31:0] m_data;
    wire m_valid;
    reg m_ready = 0;

    register_slice #(.DATA_WIDTH(32)) dut (
        .clk(clk), .rst_n(rst_n),
        .s_data(s_data), .s_valid(s_valid), .s_ready(s_ready),
        .m_data(m_data), .m_valid(m_valid), .m_ready(m_ready)
    );

    // Reference model: one stored word and one occupancy bit.
    reg expected_valid = 0;
    reg [31:0] expected_data = 0;
    integer accepted = 0;
    integer delivered = 0;
    integer stalled_cycles = 0;
    integer i;

    // Check the values sampled at each rising edge, before DUT updates.
    always @(posedge clk) begin
        if (!rst_n) begin
            expected_valid = 0;
        end else begin
            if (m_valid !== expected_valid)
                $fatal(1, "Output-valid mismatch");

            if (expected_valid && m_data !== expected_data)
                $fatal(1, "Output payload mismatch");

            if (s_ready !== (!expected_valid || m_ready))
                $fatal(1, "Input-ready mismatch");

            if (s_valid && s_ready)
                accepted = accepted + 1;

            if (m_valid && m_ready)
                delivered = delivered + 1;

            if (m_valid && !m_ready)
                stalled_cycles = stalled_cycles + 1;

            if (s_ready) begin
                expected_valid = s_valid;
                if (s_valid)
                    expected_data = s_data;
            end
        end
    end

    // Drive away from the sampling edge to avoid testbench races.
    task drive;
        input valid;
        input [31:0] payload;
        input ready;
        begin
            @(negedge clk);
            s_valid = valid;
            s_data = payload;
            m_ready = ready;
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_register_slice_wave);

        // Initial synchronous reset.
        repeat (3) @(negedge clk);
        rst_n = 1;

        // Capture A, then hold it while B waits upstream.
        drive(1, 32'hAAAA_0001, 0);
        repeat (3)
            drive(1, 32'hBBBB_0002, 0);

        // Deliver A and replace it with B, then replace B with C.
        drive(1, 32'hBBBB_0002, 1);
        drive(1, 32'hCCCC_0003, 1);

        // Deliver C without replacement, then remain empty.
        drive(0, 32'h0000_0000, 1);
        drive(0, 32'h0000_0000, 1);

        // Capture D and reset while it is stalled.
        drive(1, 32'hDDDD_0004, 0);
        drive(0, 32'h0000_0000, 0);

        @(negedge clk);
        rst_n = 0;
        repeat (2) @(negedge clk);
        rst_n = 1;

        drive(0, 32'h0000_0000, 1);

        // Continuous traffic: one replacement per clock cycle.
        for (i = 0; i < 8; i = i + 1)
            drive(1, 32'h1000_0000 + i, 1);

        // Drain the last word.
        drive(0, 32'h0000_0000, 1);
        drive(0, 32'h0000_0000, 1);

        @(negedge clk);
        if (accepted != 12 || delivered != 11 || stalled_cycles == 0)
            $fatal(1, "Expected traffic scenarios were not completed");

        $display("PASS: accepted=%0d delivered=%0d stalled_cycles=%0d",
                 accepted, delivered, stalled_cycles);
        $display("One accepted word was intentionally discarded by reset.");
        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "Simulation timeout");
    end
endmodule
