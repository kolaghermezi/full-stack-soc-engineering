`timescale 1ns/1ps
module waveform_dump;
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_fifo_async_sram);
    end
endmodule
