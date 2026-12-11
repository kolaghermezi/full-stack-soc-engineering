`timescale 1ns/1ps
`default_nettype none

module tb_stream_crossbar_system;
    parameter integer INPUTS=2, OUTPUTS=2, DATA_WIDTH=32, SEED=1;
    localparam integer DW=(OUTPUTS>1)?$clog2(OUTPUTS):1;
    localparam integer QUEUES=INPUTS*OUTPUTS, LIMIT=4096;

    reg clk=0;
    always #5 clk=~clk;
    reg rst_n=0;
    reg [INPUTS-1:0] in_valid=0;
    wire [INPUTS-1:0] in_ready;
    reg [INPUTS*DATA_WIDTH-1:0] in_data=0;
    reg [INPUTS*DW-1:0] in_dest=0;
    wire [OUTPUTS-1:0] out_valid;
    reg [OUTPUTS-1:0] out_ready=0;
    wire [OUTPUTS*DATA_WIDTH-1:0] out_data;

    stream_crossbar_system #(
        .INPUTS(INPUTS), .OUTPUTS(OUTPUTS), .DATA_WIDTH(DATA_WIDTH)
    ) dut(.*);

    reg [DATA_WIDTH-1:0] expected [0:QUEUES-1][0:LIMIT-1];
    integer accepted_cycle [0:QUEUES-1][0:LIMIT-1];
    integer head [0:QUEUES-1], tail [0:QUEUES-1];
    integer sequence_id [0:INPUTS-1];
    reg pending [0:INPUTS-1];
    reg [DATA_WIDTH-1:0] payload [0:INPUTS-1];
    integer destination [0:INPUTS-1];

    reg [OUTPUTS-1:0] was_stalled=0;
    reg [OUTPUTS*DATA_WIDTH-1:0] stalled_data=0;
    integer accepted=0, delivered=0, ticks=0, flushed=0;
    integer invalid_probes=0, stall_checks=0, simultaneous=0;
    integer epoch, cycle, i, q;
    reg [31:0] rng;

    function [31:0] random_word;
        input integer ignored;
        begin
            rng=rng^(rng<<13);
            rng=rng^(rng>>17);
            rng=rng^(rng<<5);
            random_word=rng;
        end
    endfunction

    task reset_system;
        integer k;
        begin
            @(negedge clk);
            rst_n=0;
            in_valid=0;
            out_ready=0;
            #1;
            if (in_ready!==0 || out_valid!==0)
                $fatal(1,"Visible handshake during reset");
            flushed=flushed+accepted-delivered;
            repeat(3) @(posedge clk);
            @(negedge clk);
            for(k=0;k<QUEUES;k=k+1) begin
                head[k]=0;
                tail[k]=0;
            end
            for(k=0;k<INPUTS;k=k+1) begin
                pending[k]=0;
                sequence_id[k]=0;
            end
            accepted=0;
            delivered=0;
            was_stalled=0;
            rst_n=1;
            #1;
            if(out_valid!==0)
                $fatal(1,"Reset did not flush output storage");
        end
    endtask

    // mode 0: traffic; mode 1: drain; mode 2: blocked sinks.
    task tick;
        input integer mode;
        input integer iteration;
        integer k, port, queue, match_queue, match_count;
        integer arrivals, departures;
        begin
            @(negedge clk);
            for(k=0;k<INPUTS;k=k+1) begin
                if(!pending[k] && mode!=1 && (random_word(0)%4)!=0) begin
                    pending[k]=1;
                    payload[k]=sequence_id[k]*INPUTS+k;
                    destination[k]=(iteration<80)?0:
                        (random_word(0)%OUTPUTS);
                end
                in_valid[k]=pending[k];
                in_data[k*DATA_WIDTH +: DATA_WIDTH]=payload[k];
                in_dest[k*DW +: DW]=destination[k];
            end
            for(port=0;port<OUTPUTS;port=port+1)
                out_ready[port]=(mode==1)?1:
                    ((mode==2 || iteration<24)?0:
                     ((random_word(0)%4)!=0));

            @(posedge clk);
            ticks=ticks+1;
            arrivals=0;
            departures=0;

            for(port=0;port<OUTPUTS;port=port+1) begin
                if(was_stalled[port]) begin
                    stall_checks=stall_checks+1;
                    if(out_valid[port]!==1'b1 ||
                       out_data[port*DATA_WIDTH +: DATA_WIDTH]!==
                       stalled_data[port*DATA_WIDTH +: DATA_WIDTH])
                        $fatal(1,"Unstable stalled output %0d",port);
                end
            end

            for(k=0;k<INPUTS;k=k+1) begin
                if(in_valid[k] && in_ready[k]) begin
                    queue=k*OUTPUTS+destination[k];
                    if(tail[queue]>=LIMIT)
                        $fatal(1,"Scoreboard capacity");
                    expected[queue][tail[queue]]=payload[k];
                    accepted_cycle[queue][tail[queue]]=ticks;
                    tail[queue]=tail[queue]+1;
                    accepted=accepted+1;
                    arrivals=arrivals+1;
                    sequence_id[k]=sequence_id[k]+1;
                    pending[k]=0;
                end
            end

            for(port=0;port<OUTPUTS;port=port+1) begin
                if(out_valid[port] && out_ready[port]) begin
                    match_count=0;
                    match_queue=0;
                    for(k=0;k<INPUTS;k=k+1) begin
                        queue=k*OUTPUTS+port;
                        if(head[queue]<tail[queue] &&
                           expected[queue][head[queue]]===
                           out_data[port*DATA_WIDTH +: DATA_WIDTH]) begin
                            match_count=match_count+1;
                            match_queue=queue;
                        end
                    end
                    if(match_count!=1)
                        $fatal(1,
                            "Wrong/duplicate/reordered delivery on output %0d",
                            port);
                    if(ticks-accepted_cycle[match_queue][head[match_queue]]<2)
                        $fatal(1,"Missing ingress/egress registration");
                    head[match_queue]=head[match_queue]+1;
                    delivered=delivered+1;
                    departures=departures+1;
                end
            end

            if(arrivals>0 && departures>0)
                simultaneous=simultaneous+1;
            was_stalled=out_valid & ~out_ready;
            stalled_data=out_data;
        end
    endtask

    initial begin
        rng=SEED;
        if(rng==0) rng=1;
        if ((1<<DATA_WIDTH)<INPUTS && DATA_WIDTH<31)
            $fatal(1,"Test payload too narrow for source tags");

        reset_system;

        if ((1<<DW)>OUTPUTS) begin
            for(cycle=0;cycle<4;cycle=cycle+1) begin
                @(negedge clk);
                in_valid={INPUTS{1'b1}};
                in_dest={INPUTS*DW{1'b1}};
                out_ready={OUTPUTS{1'b1}};
                @(posedge clk);
                if(in_ready!==0 || out_valid!==0)
                    $fatal(1,"Invalid destination was accepted or delivered");
                invalid_probes=invalid_probes+INPUTS;
            end
            reset_system;
        end

        // Reset while accepted transactions remain buffered.
        for(cycle=0;cycle<16;cycle=cycle+1)
            tick(2,cycle);
        if(accepted==delivered)
            $fatal(1,"Reset-flush scenario was not reached");
        reset_system;

        for(epoch=0;epoch<3;epoch=epoch+1) begin
            for(cycle=0;cycle<600;cycle=cycle+1)
                tick(0,cycle);
            for(cycle=0;cycle<INPUTS*OUTPUTS*8+64;cycle=cycle+1)
                tick(1,cycle);

            for(i=0;i<INPUTS;i=i+1)
                if(pending[i])
                    $fatal(1,"Source failed to drain");
            if(accepted!=delivered || out_valid!==0)
                $fatal(1,
                    "Lost data/deadlock: accepted=%0d delivered=%0d",
                    accepted,delivered);
            for(q=0;q<QUEUES;q=q+1)
                if(head[q]!=tail[q])
                    $fatal(1,"Nonempty scoreboard after drain");
        end

        if(stall_checks==0 || simultaneous==0 ||
           flushed==0 || delivered<100)
            $fatal(1,"Required traffic scenarios missing");

        $display(
            "PASS system inputs=%0d outputs=%0d width=%0d seed=%0d accepted=%0d delivered=%0d flushed=%0d stall_checks=%0d simultaneous=%0d invalid_probes=%0d",
            INPUTS,OUTPUTS,DATA_WIDTH,SEED,accepted,delivered,flushed,
            stall_checks,simultaneous,invalid_probes);
        $finish;
    end

    initial begin
        #1000000;
        $fatal(1,"Watchdog timeout");
    end
endmodule

`default_nettype wire
