`default_nettype none

// Yosys-compatible model for SKY130 udp_dff$P.
// Based on the OpenROAD formal PDK workaround.
//
// No reset: the initial state is deliberately unconstrained.

module sky130_fd_sc_hd__udp_dff$P (
    output reg Q,
    input wire D,
    input wire CLK
);
    always @(posedge CLK)
        Q <= D;
endmodule

`default_nettype wire

// Yosys-compatible SKY130 2:1 multiplexer primitive.
// Port order matches the installed PDK:
// X, A0, A1, S.

module sky130_fd_sc_hd__udp_mux_2to1 (
    output wire X,
    input wire A0,
    input wire A1,
    input wire S
);
    assign X = S ? A1 : A0;
endmodule
