`timescale 1ns/1ps
`default_nettype none

// One ingress entry per source, crossbar, one egress entry per destination.
// Lane 0 occupies the least-significant packed slices.
module stream_crossbar_system #(
    parameter integer INPUTS = 2,
    parameter integer OUTPUTS = 2,
    parameter integer DATA_WIDTH = 32,
    parameter integer DEST_WIDTH = (OUTPUTS > 1) ? $clog2(OUTPUTS) : 1
) (
    input wire clk,
    input wire rst_n,
    input wire [INPUTS-1:0] in_valid,
    output wire [INPUTS-1:0] in_ready,
    input wire [INPUTS*DATA_WIDTH-1:0] in_data,
    input wire [INPUTS*DEST_WIDTH-1:0] in_dest,
    output wire [OUTPUTS-1:0] out_valid,
    input wire [OUTPUTS-1:0] out_ready,
    output wire [OUTPUTS*DATA_WIDTH-1:0] out_data
);
    localparam integer ENTRY_WIDTH = DATA_WIDTH + DEST_WIDTH;

    wire [INPUTS-1:0] fabric_valid, fabric_ready;
    wire [INPUTS*DATA_WIDTH-1:0] fabric_data;
    wire [INPUTS*DEST_WIDTH-1:0] fabric_dest;
    wire [OUTPUTS-1:0] fabric_out_valid, fabric_out_ready;
    wire [OUTPUTS*DATA_WIDTH-1:0] fabric_out_data;

    initial begin
        if (INPUTS < 1 || OUTPUTS < 1 || DATA_WIDTH < 1)
            $fatal(1, "System dimensions must be positive");
        if (DEST_WIDTH != ((OUTPUTS > 1) ? $clog2(OUTPUTS) : 1))
            $fatal(1, "DEST_WIDTH must equal max(1, clog2(OUTPUTS))");
    end

    genvar i, o;
    generate
        for (i = 0; i < INPUTS; i = i + 1) begin: ingress
            wire [ENTRY_WIDTH-1:0] entry;
            wire slice_ready;
            wire legal_destination =
                in_dest[i*DEST_WIDTH +: DEST_WIDTH] < OUTPUTS;

            assign in_ready[i] = rst_n && legal_destination && slice_ready;
            assign fabric_data[i*DATA_WIDTH +: DATA_WIDTH] =
                entry[DATA_WIDTH-1:0];
            assign fabric_dest[i*DEST_WIDTH +: DEST_WIDTH] =
                entry[ENTRY_WIDTH-1:DATA_WIDTH];

            register_slice #(.DATA_WIDTH(ENTRY_WIDTH)) buffer (
                .clk(clk),
                .rst_n(rst_n),
                .s_data({in_dest[i*DEST_WIDTH +: DEST_WIDTH],
                         in_data[i*DATA_WIDTH +: DATA_WIDTH]}),
                .s_valid(rst_n && legal_destination && in_valid[i]),
                .s_ready(slice_ready),
                .m_data(entry),
                .m_valid(fabric_valid[i]),
                .m_ready(fabric_ready[i])
            );
        end
    endgenerate

    stream_crossbar #(
        .INPUTS(INPUTS),
        .OUTPUTS(OUTPUTS),
        .DATA_WIDTH(DATA_WIDTH),
        .DEST_WIDTH(DEST_WIDTH)
    ) fabric (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(fabric_valid),
        .in_ready(fabric_ready),
        .in_data(fabric_data),
        .in_dest(fabric_dest),
        .out_valid(fabric_out_valid),
        .out_ready(fabric_out_ready),
        .out_data(fabric_out_data)
    );

    generate
        for (o = 0; o < OUTPUTS; o = o + 1) begin: egress
            wire slice_valid;
            assign out_valid[o] = rst_n && slice_valid;

            register_slice #(.DATA_WIDTH(DATA_WIDTH)) buffer (
                .clk(clk),
                .rst_n(rst_n),
                .s_data(fabric_out_data[o*DATA_WIDTH +: DATA_WIDTH]),
                .s_valid(fabric_out_valid[o]),
                .s_ready(fabric_out_ready[o]),
                .m_data(out_data[o*DATA_WIDTH +: DATA_WIDTH]),
                .m_valid(slice_valid),
                .m_ready(rst_n && out_ready[o])
            );
        end
    endgenerate
endmodule

`default_nettype wire
