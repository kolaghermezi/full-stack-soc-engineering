`timescale 1ns/1ps
`default_nettype none
module tb_stream_crossbar;
    parameter integer INPUTS=2, OUTPUTS=2, DATA_WIDTH=32, SEED=1;
    localparam integer DW=(OUTPUTS>1)?$clog2(OUTPUTS):1;
    localparam integer SB=$clog2(INPUTS);
    reg clk=0, rst_n=0;
    always #5 clk=~clk;
    reg [INPUTS-1:0] in_valid=0;
    wire [INPUTS-1:0] in_ready;
    reg [INPUTS*DATA_WIDTH-1:0] in_data=0;
    reg [INPUTS*DW-1:0] in_dest=0;
    wire [OUTPUTS-1:0] out_valid;
    reg [OUTPUTS-1:0] out_ready=0;
    wire [OUTPUTS*DATA_WIDTH-1:0] out_data;
    stream_crossbar #(.INPUTS(INPUTS),.OUTPUTS(OUTPUTS),
        .DATA_WIDTH(DATA_WIDTH)) dut(.*);

    integer sequence_no [0:INPUTS-1];
    integer source_transfers [0:INPUTS-1];
    integer service_age [0:INPUTS-1];
    integer matched [0:INPUTS-1];
    reg [INPUTS-1:0] accepted=0;
    reg [OUTPUTS-1:0] stalled=0;
    reg [OUTPUTS*DATA_WIDTH-1:0] prior_data=0;
    integer cycle_count=0, transfers=0, max_parallel=0;
    integer stall_cycles=0, reset_edges=0;
    integer i,j,k,n,src,dest,ins,outs;
    reg [31:0] rng;
    function [31:0] prng(input [31:0] x);
        reg [31:0] y;
        begin y=x^(x<<13); y=y^(y>>17); prng=y^(y<<5); end
    endfunction

    // No arbitration implementation is mirrored here. Each output transfer is
    // matched to its uniquely encoded source transaction at the same edge.
    always @(posedge clk) begin
        cycle_count=cycle_count+1;
        accepted=in_valid & in_ready;
        ins=0; outs=0;
        for (i=0;i<INPUTS;i=i+1) matched[i]=0;
        if (!rst_n) begin
            reset_edges=reset_edges+1;
            if (out_valid!==0 || in_ready!==0) $fatal(1,"Reset gating");
            stalled=0;
            for (i=0;i<INPUTS;i=i+1) service_age[i]=0;
        end else begin
            for (j=0;j<OUTPUTS;j=j+1) begin
                if (stalled[j] && (!out_valid[j] ||
                    out_data[j*DATA_WIDTH +: DATA_WIDTH] !==
                    prior_data[j*DATA_WIDTH +: DATA_WIDTH]))
                    $fatal(1,"Output changed under stall: %0d",j);
                if (out_valid[j]) begin
                    if (SB==0) src=0;
                    else src=out_data[j*DATA_WIDTH +: DATA_WIDTH] & ((1<<SB)-1);
                    if (src>=INPUTS) $fatal(1,"Invalid source encoding");
                    if (!in_valid[src] || in_dest[src*DW +: DW]!=j ||
                        in_data[src*DATA_WIDTH +: DATA_WIDTH] !==
                        out_data[j*DATA_WIDTH +: DATA_WIDTH])
                        $fatal(1,"Misroute or payload mismatch");
                    if (out_ready[j]) begin
                        if (!in_ready[src]) $fatal(1,"Output without input acceptance");
                        matched[src]=matched[src]+1;
                        outs=outs+1;
                    end else stall_cycles=stall_cycles+1;
                end
            end
            for (i=0;i<INPUTS;i=i+1) begin
                if (accepted[i]) begin
                    ins=ins+1; source_transfers[i]=source_transfers[i]+1;
                    if (matched[i]!=1) $fatal(1,"Loss or duplication");
                end else if (matched[i]!=0) $fatal(1,"Unaccepted delivery");
                if (!in_valid[i] || accepted[i]) service_age[i]=0;
                else begin
                    dest=in_dest[i*DW +: DW];
                    if (dest<OUTPUTS && out_valid[dest] && out_ready[dest])
                        service_age[i]=service_age[i]+1;
                    if (service_age[i]>INPUTS) $fatal(1,"Service-event fairness bound");
                end
            end
            if (ins!=outs) $fatal(1,"Conservation failure");
            transfers=transfers+outs;
            if (outs>max_parallel) max_parallel=outs;
            stalled=out_valid & ~out_ready;
            prior_data=out_data;
        end
    end

    // Drivers change only on falling edges. An unaccepted valid item, including
    // its route, remains stable until accepted or a coordinated reset.
    // mode: 0 drain, 1 stall all->0, 2 ready all->0, 3 random, 4 independent.
    task step(input integer mode, input integer highest_only);
        begin
            @(negedge clk);
            for (k=0;k<OUTPUTS;k=k+1) begin
                rng=prng(rng);
                out_ready[k]=(mode==1)?0:((mode==3)?rng[0]:1);
            end
            for (k=0;k<INPUTS;k=k+1) begin
                if (!in_valid[k] || accepted[k]) begin
                    rng=prng(rng);
                    in_valid[k]=(mode!=0) && (!highest_only || k==INPUTS-1)
                                && ((mode!=3) || rng[3:0]<12);
                    if (in_valid[k]) begin
                        in_data[k*DATA_WIDTH +: DATA_WIDTH]=
                            (sequence_no[k]<<SB)|k;
                        sequence_no[k]=sequence_no[k]+1;
                        if (mode==3) begin
                            rng=prng(rng); in_dest[k*DW +: DW]=rng%OUTPUTS;
                        end else if (mode==4) in_dest[k*DW +: DW]=k%OUTPUTS;
                        else in_dest[k*DW +: DW]=0;
                    end
                end
            end
            @(posedge clk); #1;
        end
    endtask

    task drain;
        begin
            for(n=0;n<INPUTS+4;n=n+1) step(0,0);
            if (in_valid!==0 || out_valid!==0) $fatal(1,"Drain did not finish");
        end
    endtask

    task reset_epoch;
        begin
            @(negedge clk); rst_n=0; in_valid=0; out_ready=0;
            repeat(2) @(posedge clk);
            @(negedge clk); rst_n=1;
        end
    endtask

    initial begin
        if (DATA_WIDTH<SB) $fatal(1,"TB needs enough source tag bits");
        rng=SEED;
        for(k=0;k<INPUTS;k=k+1) begin
            sequence_no[k]=0;source_transfers[k]=0;service_age[k]=0;
        end
        reset_epoch();
        // Lower priority source presents first; later contenders must not
        // replace its stalled output even if they have earlier priority.
        step(1,1);
        repeat(12) step(1,0);
        repeat(80) step(2,0);
        drain();
        repeat(40) step(4,0);
        drain();
        repeat(2000) step(3,0);
        drain();
        repeat(8) step(1,0);
        reset_epoch();
        repeat(200) step(3,0);
        drain();
        if ((1<<DW)>OUTPUTS) begin
            // Deliberately malformed route: block it, never alias or drop it.
            @(negedge clk); in_valid=0; in_valid[0]=1;
            in_data=0; in_dest=0; in_dest[0 +: DW]=OUTPUTS;
            @(posedge clk); #1;
            if (in_ready[0]!==0 || out_valid!==0) $fatal(1,"Invalid route accepted");
            reset_epoch();
        end
        for(k=0;k<INPUTS;k=k+1)
            if(source_transfers[k]==0) $fatal(1,"Source never exercised");
        if(max_parallel!=((INPUTS<OUTPUTS)?INPUTS:OUTPUTS))
            $fatal(1,"Independent outputs did not transfer concurrently");
        if(stall_cycles<10 || transfers<100) $fatal(1,"Insufficient exercise");
        $display("PASS inputs=%0d outputs=%0d width=%0d seed=%0d cycles=%0d transfers=%0d parallel=%0d stalled=%0d reset_edges=%0d",
            INPUTS,OUTPUTS,DATA_WIDTH,SEED,cycle_count,transfers,
            max_parallel,stall_cycles,reset_edges);
        $finish;
    end
    initial begin #1000000; $fatal(1,"Testbench timeout"); end
endmodule
`default_nettype wire
