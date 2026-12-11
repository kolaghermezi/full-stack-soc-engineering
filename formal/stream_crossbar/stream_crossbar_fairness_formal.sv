`default_nettype none

module stream_crossbar_fairness_formal #(
    parameter integer INPUTS=2,
    parameter integer OUTPUTS=2,
    parameter integer DATA_WIDTH=32,
    parameter integer DW=(OUTPUTS>1)?$clog2(OUTPUTS):1
)(input wire clk);

    localparam integer CW=(INPUTS>1)?$clog2(INPUTS+1):1;

    (* anyseq *) reg rst_n;
    (* anyseq *) reg [INPUTS-1:0] in_valid;
    (* anyseq *) reg [INPUTS*DATA_WIDTH-1:0] in_data;
    (* anyseq *) reg [INPUTS*DW-1:0] in_dest;
    (* anyseq *) reg [OUTPUTS-1:0] out_ready;

    wire [INPUTS-1:0] in_ready;
    wire [OUTPUTS-1:0] out_valid;
    wire [OUTPUTS*DATA_WIDTH-1:0] out_data;

    stream_crossbar #(
        .INPUTS(INPUTS),
        .OUTPUTS(OUTPUTS),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut(.*);

    reg past_valid=0;

    always @(posedge clk) begin
        past_valid<=1;
        if(!past_valid) assume(!rst_n);
    end

    genvar i,o;
    generate
        for(i=0;i<INPUTS;i=i+1) begin: watch_source
            reg [CW-1:0] bypasses;
            wire [DW-1:0] destination=in_dest[i*DW +: DW];

            always @(posedge clk) begin
                if(rst_n && in_valid[i])
                    assume(destination<OUTPUTS);

                if(past_valid && rst_n && $past(rst_n) &&
                   $past(in_valid[i] && !in_ready[i])) begin
                    assume(in_valid[i]);
                    assume(in_data[i*DATA_WIDTH +: DATA_WIDTH]==
                           $past(in_data[i*DATA_WIDTH +: DATA_WIDTH]));
                    assume(destination==$past(destination));
                end

                if(!rst_n) bypasses<=0;
                else begin
                    assert(bypasses<INPUTS);

                    if(!in_valid[i] || (in_valid[i] && in_ready[i]))
                        bypasses<=0;
                    else if(destination<OUTPUTS &&
                            out_valid[destination] &&
                            out_ready[destination])
                        bypasses<=bypasses+1'b1;

                    cover(in_valid[i] && in_ready[i] &&
                          bypasses==INPUTS-1);
                end
            end
        end

        for(o=0;o<OUTPUTS;o=o+1) begin: work_conservation
            reg request_present;
            integer k;

            always @* begin
                request_present=0;
                for(k=0;k<INPUTS;k=k+1)
                    if(in_valid[k] &&
                       in_dest[k*DW +: DW]==o)
                        request_present=1;
            end

            always @(posedge clk)
                if(rst_n)
                    assert(out_valid[o]==request_present);
        end
    endgenerate

endmodule
`default_nettype wire
