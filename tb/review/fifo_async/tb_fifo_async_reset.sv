
`timescale 1ns/1ps
`default_nettype none

module tb_fifo_async_reset;

    localparam integer DATA_WIDTH = 8;
    localparam integer DEPTH = 4;

    reg wr_clk = 1'b0;
    reg rd_clk = 1'b0;

    // Different clock frequencies.
    always #5 wr_clk = ~wr_clk;  // 10 ns period
    always #7 rd_clk = ~rd_clk;  // 14 ns period

    reg wr_rst_n = 1'b0;
    reg rd_rst_n = 1'b0;

    reg in_valid = 1'b0;
    wire in_ready;
    reg [DATA_WIDTH-1:0] in_data = '0;
    wire full;

    wire out_valid;
    reg out_ready = 1'b0;
    wire [DATA_WIDTH-1:0] out_data;
    wire empty;

    integer errors = 0;
    integer cycles;

    fifo_async #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .full(full),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data),
        .empty(empty)
    );

    // ------------------------------------------------------------
    // Basic check
    // ------------------------------------------------------------

    task check_flags_after_reset;
        begin
            if (full !== 1'b0) begin
                $display("ERROR: full not zero after reset");
                errors = errors + 1;
            end

            if (empty !== 1'b1) begin
                $display("ERROR: empty not one after reset");
                errors = errors + 1;
            end

            if (dut.wr_ptr_bin !== 0 ||
                dut.rd_ptr_bin !== 0) begin
                $display("ERROR: pointers not zero after reset");
                errors = errors + 1;
            end
        end
    endtask

    // ------------------------------------------------------------
    // Apply coordinated reset
    // ------------------------------------------------------------

    task apply_reset;
        begin
            @(negedge wr_clk);
            in_valid = 1'b0;
            wr_rst_n = 1'b0;

            @(negedge rd_clk);
            out_ready = 1'b0;
            rd_rst_n = 1'b0;

            repeat (3) @(posedge wr_clk);
            repeat (3) @(posedge rd_clk);
            #1;

            check_flags_after_reset();
        end
    endtask

    // ------------------------------------------------------------
    // Write one byte, with timeout
    // ------------------------------------------------------------

    task write_byte(input [7:0] value);
        begin
            @(negedge wr_clk);
            in_data = value;
            in_valid = 1'b1;

            cycles = 0;

            while (in_ready !== 1'b1 && cycles < 30) begin
                @(negedge wr_clk);
                cycles = cycles + 1;
            end

            if (in_ready !== 1'b1) begin
                $display("ERROR: write timeout");
                errors = errors + 1;
            end else begin
                @(posedge wr_clk);
                #1;
            end

            @(negedge wr_clk);
            in_valid = 1'b0;
        end
    endtask

    // ------------------------------------------------------------
    // Read one byte, with timeout
    // ------------------------------------------------------------

    task read_byte(input [7:0] expected);
        reg [7:0] observed;
        begin
            @(negedge rd_clk);
            out_ready = 1'b0;

            cycles = 0;

            while (out_valid !== 1'b1 && cycles < 30) begin
                @(negedge rd_clk);
                cycles = cycles + 1;
            end

            if (out_valid !== 1'b1) begin
                $display("ERROR: read timeout");
                errors = errors + 1;
            end else begin
                observed = out_data;
                out_ready = 1'b1;

                @(posedge rd_clk);
                #1;

                if (observed !== expected) begin
                    $display(
                        "ERROR: data mismatch expected=%02h actual=%02h",
                        expected, observed
                    );
                    errors = errors + 1;
                end
            end

            @(negedge rd_clk);
            out_ready = 1'b0;
        end
    endtask

    // ------------------------------------------------------------
    // Test sequences
    // ------------------------------------------------------------

    initial begin
        $dumpfile("fifo_async_reset.vcd");
        $dumpvars(0, tb_fifo_async_reset);

        // TEST 1: Simultaneous reset release.
        $display("TEST 1: Coordinated reset release");

        apply_reset();

        @(negedge wr_clk);
        wr_rst_n = 1'b1;

        @(negedge rd_clk);
        rd_rst_n = 1'b1;

        repeat (4) @(posedge wr_clk);
        repeat (4) @(posedge rd_clk);
        #1;

        check_flags_after_reset();

        write_byte(8'hA1);
        read_byte(8'hA1);

        $display("TEST 1 completed");

        // TEST 2: Write domain released first.
        $display("TEST 2: Write reset released first");

        apply_reset();

        @(negedge wr_clk);
        wr_rst_n = 1'b1;

        repeat (4) @(posedge wr_clk);

        @(negedge rd_clk);
        rd_rst_n = 1'b1;

        repeat (4) @(posedge rd_clk);
        #1;

        check_flags_after_reset();

        write_byte(8'hB2);
        read_byte(8'hB2);

        $display("TEST 2 completed");

        // TEST 3: Read domain released first.
        $display("TEST 3: Read reset released first");

        apply_reset();

        @(negedge rd_clk);
        rd_rst_n = 1'b1;

        repeat (4) @(posedge rd_clk);

        @(negedge wr_clk);
        wr_rst_n = 1'b1;

        repeat (4) @(posedge wr_clk);
        #1;

        check_flags_after_reset();

        write_byte(8'hC3);
        read_byte(8'hC3);

        $display("TEST 3 completed");

        // TEST 4: Reset-time attempted write.
        //
        // This intentionally violates the recommended
        // external quiescence contract.
        //
        // It demonstrates the present RTL behavior,
        // rather than demanding that the interface
        // reject the write.

        $display("TEST 4: Reset-time write diagnostic");

        apply_reset();

        @(negedge wr_clk);
        in_valid = 1'b1;
        in_data = 8'hA5;

        #1;

        if (in_ready === 1'b1)
            $display(
                "OBSERVED: in_ready remains asserted during reset"
            );
        else begin
            $display(
                "ERROR: unexpected reset-time in_ready value"
            );
            errors = errors + 1;
        end

        @(posedge wr_clk);
        #1;

        if (dut.mem[0] === 8'hA5 &&
            dut.wr_ptr_bin === 0) begin
            $display(
                "OBSERVED: memory written while pointer held in reset"
            );
        end else begin
            $display(
                "ERROR: expected reset-time write behavior not observed"
            );
            errors = errors + 1;
        end

        @(negedge wr_clk);
        in_valid = 1'b0;

        // --------------------------------------------------------
        // Final result
        // --------------------------------------------------------

        if (errors == 0)
            $display("PHASE 11 RESET TESTS: PASS");
        else
            $display(
                "PHASE 11 RESET TESTS: FAIL (%0d errors)",
                errors
            );

        if (errors != 0) $fatal(1, "Reset review failed: %0d errors", errors);
        $finish;
    end

    // Global timeout.
    initial begin
        #10000;
        $fatal(1, "Simulation timeout");
    end

endmodule

`default_nettype wire
