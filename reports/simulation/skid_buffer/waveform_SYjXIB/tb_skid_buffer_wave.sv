`timescale 1ns/1ps

module tb_skid_buffer_wave;
    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg in_valid = 0;
    reg [31:0] in_data = 0;
    wire in_ready;

    wire out_valid;
    wire [31:0] out_data;
    reg out_ready = 0;

    skid_buffer #(
        .DATA_WIDTH(32),
        .CLEAR_DATA_ON_RESET(1'b0)
    ) dut (
        .clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data)
    );

    // Independent two-entry reference queue.
    reg [31:0] expected [0:1];
    integer count = 0;
    integer accepted = 0;
    integer delivered = 0;
    integer i;

    always @(posedge clk) begin
        if (!rst_n) begin
            count = 0;
        end else begin
            if (in_ready !== (count < 2))
                $fatal(1, "Input-ready mismatch");

            if (out_valid !== (count != 0))
                $fatal(1, "Output-valid mismatch");

            if (count != 0 && out_data !== expected[0])
                $fatal(1, "Payload mismatch");

            // Retire the old head before appending a new word.
            if (out_valid && out_ready) begin
                expected[0] = expected[1];
                count = count - 1;
                delivered = delivered + 1;
            end

            if (in_valid && in_ready) begin
                expected[count] = in_data;
                count = count + 1;
                accepted = accepted + 1;
            end
        end
    end

    // Change stimulus away from the rising sampling edge.
    task drive;
        input valid;
        input [31:0] payload;
        input ready;
        begin
            @(negedge clk);
            in_valid = valid;
            in_data = payload;
            out_ready = ready;
        end
    endtask

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_skid_buffer_wave);

        repeat (3) @(negedge clk);
        rst_n = 1;

        // Fill head with A and skid entry with B.
        drive(1, 32'hAAAA_0001, 0);
        drive(1, 32'hBBBB_0002, 0);

        // C waits upstream while the full buffer is stalled.
        repeat (3)
            drive(1, 32'hCCCC_0003, 0);

        // Full buffer delivers A but cannot yet accept C.
        drive(1, 32'hCCCC_0003, 1);

        // At occupancy one: deliver B and accept C together.
        drive(1, 32'hCCCC_0003, 1);

        // Deliver C and replace it with D.
        drive(1, 32'hDDDD_0004, 1);

        // Drain D and remain empty.
        drive(0, 0, 1);
        drive(0, 0, 1);

        // Fill both entries, then discard them using reset.
        drive(1, 32'hEEEE_0005, 0);
        drive(1, 32'hFFFF_0006, 0);
        drive(0, 0, 0);

        @(negedge clk);
        rst_n = 0;
        repeat (2) @(negedge clk);
        rst_n = 1;

        drive(0, 0, 1);

        // Sustained throughput with simultaneous transfers.
        for (i = 0; i < 8; i = i + 1)
            drive(1, 32'h1000_0000 + i, 1);

        drive(0, 0, 1);
        drive(0, 0, 1);

        @(negedge clk);
        if (count != 0 || accepted != 14 || delivered != 12)
            $fatal(1, "Traffic scenarios did not complete");

        $display("PASS: accepted=%0d delivered=%0d",
                 accepted, delivered);
        $display("Two buffered words were intentionally discarded by reset.");
        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "Simulation timeout");
    end
endmodule
