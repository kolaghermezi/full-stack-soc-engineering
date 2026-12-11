`timescale 1ns/1ps
`default_nettype none
// Isolated, unbuffered, single-clock candidate. Input 0 occupies low slices.
module stream_crossbar #(
    parameter integer INPUTS = 2,
    parameter integer OUTPUTS = 2,
    parameter integer DATA_WIDTH = 32,
    parameter integer DEST_WIDTH = (OUTPUTS > 1) ? $clog2(OUTPUTS) : 1
) (
    input  wire clk,
    input  wire rst_n,
    input  wire [INPUTS-1:0] in_valid,
    output reg  [INPUTS-1:0] in_ready,
    input  wire [INPUTS*DATA_WIDTH-1:0] in_data,
    input  wire [INPUTS*DEST_WIDTH-1:0] in_dest,
    output reg  [OUTPUTS-1:0] out_valid,
    input  wire [OUTPUTS-1:0] out_ready,
    output reg  [OUTPUTS*DATA_WIDTH-1:0] out_data
);
    localparam integer INDEX_WIDTH = (INPUTS > 1) ? $clog2(INPUTS) : 1;
    reg [INDEX_WIDTH-1:0] next_priority [0:OUTPUTS-1];
    reg [INDEX_WIDTH-1:0] held_source [0:OUTPUTS-1];
    reg [OUTPUTS-1:0] held_valid;
    reg [INDEX_WIDTH-1:0] selected [0:OUTPUTS-1];
    reg found;
    integer o, offset, candidate, s;

    initial begin
        if (INPUTS < 1 || OUTPUTS < 1 || DATA_WIDTH < 1)
            $fatal(1, "INPUTS, OUTPUTS and DATA_WIDTH must be positive");
        if (DEST_WIDTH != ((OUTPUTS > 1) ? $clog2(OUTPUTS) : 1))
            $fatal(1, "DEST_WIDTH must equal max(1, clog2(OUTPUTS))");
    end

    always_comb begin
        in_ready = {INPUTS{1'b0}};
        out_valid = {OUTPUTS{1'b0}};
        out_data = {(OUTPUTS*DATA_WIDTH){1'b0}};
        found = 1'b0;
        candidate = 0;
        offset = 0;
        for (o = 0; o < OUTPUTS; o = o + 1) begin
            selected[o] = {INDEX_WIDTH{1'b0}};
            found = 1'b0;
            if (held_valid[o]) begin
                selected[o] = held_source[o];
                found = 1'b1;
            end else begin
                for (offset = 0; offset < INPUTS; offset = offset + 1) begin
                    candidate = next_priority[o] + offset;
                    if (candidate >= INPUTS) candidate = candidate - INPUTS;
                    if (!found && in_valid[candidate] &&
                        in_dest[candidate*DEST_WIDTH +: DEST_WIDTH] == o) begin
                        selected[o] = candidate;
                        found = 1'b1;
                    end
                end
            end
            if (rst_n && found) begin
                if (in_valid[selected[o]] &&
                    in_dest[selected[o]*DEST_WIDTH +: DEST_WIDTH] == o) begin
                    out_valid[o] = 1'b1;
                    out_data[o*DATA_WIDTH +: DATA_WIDTH] =
                        in_data[selected[o]*DATA_WIDTH +: DATA_WIDTH];
                    in_ready[selected[o]] = out_ready[o];
                end
            end
        end
    end

    // Hold a presented source during backpressure. Data remains at its producer;
    // no payload register, skid buffer, or accepted-but-undelivered item exists.
    always @(posedge clk) begin
        if (!rst_n) begin
            held_valid <= {OUTPUTS{1'b0}};
            for (s = 0; s < OUTPUTS; s = s + 1) begin
                next_priority[s] <= {INDEX_WIDTH{1'b0}};
                held_source[s] <= {INDEX_WIDTH{1'b0}};
            end
        end else begin
            for (s = 0; s < OUTPUTS; s = s + 1) begin
                if (out_valid[s]) begin
                    if (out_ready[s]) begin
                        held_valid[s] <= 1'b0;
                        if (selected[s] == INPUTS-1)
                            next_priority[s] <= {INDEX_WIDTH{1'b0}};
                        else
                            next_priority[s] <= selected[s] + 1'b1;
                    end else begin
                        held_valid[s] <= 1'b1;
                        held_source[s] <= selected[s];
                    end
                end
            end
        end
    end
endmodule
`default_nettype wire
