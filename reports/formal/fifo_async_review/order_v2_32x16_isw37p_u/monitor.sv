`ifdef FIFO_ORDERING_MONITOR
    // Verification-only instrumentation in an isolated copy of fifo_async.
    // Production pointer, flag and memory logic above is unchanged.
    localparam [PTR_WIDTH-1:0] ord_depth=DEPTH;
    reg ord_wr_seen=0, ord_rd_seen=0;
    always @(posedge wr_clk) if (!wr_rst_n) ord_wr_seen<=1;
    always @(posedge rd_clk) if (!rd_rst_n) ord_rd_seen<=1;
    wire ord_init=ord_wr_seen && ord_rd_seen;
    always @* begin
        if (!ord_init) begin
            assume(!wr_rst_n); assume(!rd_rst_n);
            assume(!in_valid); assume(!out_ready);
        end else begin
            assume(wr_rst_n); assume(rd_rst_n);
        end
    end
    (* anyseq *) reg ord_choose;
    reg ord_watched=0, ord_done=0;
    reg [PTR_WIDTH-1:0] ord_tag;
    reg [DATA_WIDTH-1:0] ord_data;
    wire ord_pending=ord_watched && !ord_done;
    wire [PTR_WIDTH-1:0] ord_occupancy=wr_ptr_bin-rd_ptr_bin;
    wire [PTR_WIDTH-1:0] ord_tail=wr_ptr_bin-ord_tag;
    wire ord_take=ord_init && read_fire && ord_pending && (rd_ptr_bin==ord_tag);
    always @(posedge wr_clk) begin
        if (ord_init && write_fire && !ord_watched && ord_choose) begin
            ord_watched<=1;
            ord_tag<=wr_ptr_bin;
            ord_data<=in_data;
        end
    end
    always @(posedge rd_clk) begin
        if (ord_take) begin
            assert(out_data==ord_data);
            ord_done<=1;
        end
        cover(ord_take);
    end
    always @* begin
        if (ord_init) begin
            assert(ord_occupancy<=ord_depth);
            if (write_fire) assert(ord_occupancy<ord_depth);
            if (read_fire) assert(ord_occupancy!=0);
            if (ord_pending) begin
                // Explicit bridge from ownership to data preservation.
                assert(ord_tail!=0);
                assert(ord_tail<=ord_occupancy);
                assert(mem[ord_tag[ADDR_WIDTH-1:0]]==ord_data);
                if (write_fire)
                    assert(wr_ptr_bin[ADDR_WIDTH-1:0]!=ord_tag[ADDR_WIDTH-1:0]);
            end
        end
    end
`endif
