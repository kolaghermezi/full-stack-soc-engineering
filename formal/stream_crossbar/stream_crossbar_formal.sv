`default_nettype none
module stream_crossbar_formal #(
    parameter integer INPUTS=2, OUTPUTS=2, DATA_WIDTH=8,
    parameter integer DW=(OUTPUTS>1)?$clog2(OUTPUTS):1
)(input wire clk);
    (* anyseq *) reg rst_n;
    (* anyseq *) reg [INPUTS-1:0] in_valid;
    (* anyseq *) reg [INPUTS*DATA_WIDTH-1:0] in_data;
    (* anyseq *) reg [INPUTS*DW-1:0] in_dest;
    (* anyseq *) reg [OUTPUTS-1:0] out_ready;
    wire [INPUTS-1:0] in_ready;
    wire [OUTPUTS-1:0] out_valid;
    wire [OUTPUTS*DATA_WIDTH-1:0] out_data;
    stream_crossbar #(.INPUTS(INPUTS),.OUTPUTS(OUTPUTS),
        .DATA_WIDTH(DATA_WIDTH)) dut(.*);
    reg past_valid=0;
    reg [INPUTS-1:0] source_seen=0;
    reg stall_seen=0;
    integer i,j,nin,nout,matches;
    reg match_data;

    always @(posedge clk) begin
        past_valid<=1;
        if (!past_valid) assume(!rst_n);
        if (!rst_n) begin
            source_seen<=0; stall_seen<=0;
            assert(out_valid==0);
            assert(in_ready==0);
        end else begin
            source_seen<=source_seen | (in_valid & in_ready);
            stall_seen<=stall_seen | (|(out_valid & ~out_ready));
            nin=0; nout=0;
            for(i=0;i<INPUTS;i=i+1) begin
                if(in_valid[i]) assume(in_dest[i*DW +: DW]<OUTPUTS);
                if(in_valid[i] && in_ready[i]) begin
                    nin=nin+1;
                    assert(out_valid[in_dest[i*DW +: DW]]);
                    assert(out_ready[in_dest[i*DW +: DW]]);
                    assert(out_data[in_dest[i*DW +: DW]*DATA_WIDTH +: DATA_WIDTH]
                           ==in_data[i*DATA_WIDTH +: DATA_WIDTH]);
                end
            end
            for(j=0;j<OUTPUTS;j=j+1) begin
                matches=0; match_data=0;
                for(i=0;i<INPUTS;i=i+1) begin
                    if(in_valid[i] && in_dest[i*DW +: DW]==j) begin
                        if(in_data[i*DATA_WIDTH +: DATA_WIDTH]==
                           out_data[j*DATA_WIDTH +: DATA_WIDTH]) match_data=1;
                        if(in_ready[i]) matches=matches+1;
                    end
                end
                if(out_valid[j]) assert(match_data);
                if(out_valid[j] && out_ready[j]) begin
                    nout=nout+1; assert(matches==1);
                end else assert(matches==0);
            end
            assert(nin==nout);
            cover((&source_seen) && stall_seen && nout>0);
        end
    end

    genvar a,b;
    generate for(a=0;a<INPUTS;a=a+1) begin: producer_contract
        always @(posedge clk)
            if(past_valid && rst_n && $past(rst_n) &&
               $past(in_valid[a] && !in_ready[a])) begin
                assume(in_valid[a]);
                assume(in_data[a*DATA_WIDTH +: DATA_WIDTH]==
                       $past(in_data[a*DATA_WIDTH +: DATA_WIDTH]));
                assume(in_dest[a*DW +: DW]==$past(in_dest[a*DW +: DW]));
            end
    end
    for(b=0;b<OUTPUTS;b=b+1) begin: output_stability
        always @(posedge clk)
            if(past_valid && rst_n && $past(rst_n) &&
               $past(out_valid[b] && !out_ready[b])) begin
                assert(out_valid[b]);
                assert(out_data[b*DATA_WIDTH +: DATA_WIDTH]==
                       $past(out_data[b*DATA_WIDTH +: DATA_WIDTH]));
            end
    end endgenerate
endmodule
`default_nettype wire
