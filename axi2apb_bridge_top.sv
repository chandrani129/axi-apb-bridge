import axi2apb_pkg::*;

module axi2apb_bridge_top (
    // Assuming you are using the interfaces we defined earlier
    axi_if.slave  axi,
    apb_if.master apb
);

    // ==========================================
    // Internal Signals
    // ==========================================
    logic cmd_fifo_full, cmd_fifo_empty, cmd_fifo_push, cmd_fifo_pop;
    axi_cmd_t cmd_data_in, cmd_data_out;

    logic wdata_fifo_full, wdata_fifo_empty, wdata_fifo_push, wdata_fifo_pop;
    logic [31:0] wdata_out;

    // ==========================================
    // AXI Slave Acceptance Logic
    // ==========================================
    // We accept commands if the command FIFO is not full.
    // If both AR and AW arrive simultaneously, give priority to AW to prevent deadlock.
    
    assign axi.awready = !cmd_fifo_full;
    assign axi.wready  = !wdata_fifo_full;
    assign axi.arready = !cmd_fifo_full && !axi.awvalid; 

    // Pushing to Command FIFO
// Pushing to Command FIFO
    always_comb begin
        cmd_fifo_push = 1'b0;
        cmd_data_in   = '0;

        // ONLY accept AXI commands if reset is safely de-asserted (high)
        if (axi.resetn) begin 
            if (axi.awvalid && axi.awready) begin
                cmd_fifo_push        = 1'b1;
                cmd_data_in.is_write = 1'b1;
                cmd_data_in.id       = axi.awid;
                cmd_data_in.addr     = axi.awaddr;
                cmd_data_in.len      = axi.awlen;
                cmd_data_in.size     = axi.awsize;
            end else if (axi.arvalid && axi.arready) begin
                cmd_fifo_push        = 1'b1;
                cmd_data_in.is_write = 1'b0;
                cmd_data_in.id       = axi.arid;
                cmd_data_in.addr     = axi.araddr;
                cmd_data_in.len      = axi.arlen;
                cmd_data_in.size     = axi.arsize;
            end
        end
    end

    // Pushing to W-Data FIFO
    assign wdata_fifo_push = (axi.wvalid && axi.wready);

    // ==========================================
    // FIFO Instantiations
    // ==========================================
    sync_fifo #(
        .DATA_WIDTH($bits(axi_cmd_t)),
        .DEPTH(16)
    ) cmd_fifo_inst (
        .clk(axi.clk), .resetn(axi.resetn),
        .push(cmd_fifo_push), .data_in(cmd_data_in),
        .pop(cmd_fifo_pop),   .data_out(cmd_data_out),
        .full(cmd_fifo_full), .empty(cmd_fifo_empty)
    );

   sync_fifo #(
        .DATA_WIDTH(32),
        .DEPTH(16)
    ) wdata_fifo_inst (
        .clk(axi.clk), .resetn(axi.resetn),
        .push(wdata_fifo_push), .data_in(axi.wdata),
        .pop(wdata_fifo_pop),   .data_out(wdata_out), // <-- Changed from wdata_pop
        .full(wdata_fifo_full), .empty(wdata_fifo_empty)
    );

    // ==========================================
    // APB Master FSM Instantiation
    // ==========================================
apb_master_fsm fsm_inst (
        .clk(axi.clk), 
        .resetn(axi.resetn),
        
        // Command FIFO
        .current_cmd(cmd_data_out),
        .cmd_fifo_empty(cmd_fifo_empty),
        .cmd_fifo_pop(cmd_fifo_pop),
        
        // W-Data FIFO
        .wdata_in(wdata_out),
        .wdata_empty(wdata_fifo_empty),
        .wdata_pop(wdata_fifo_pop),                   // <-- Changed from wdata_pop
        
        // APB Bus
        .Paddr(apb.Paddr),
        .Pselx(apb.Pselx),
        .Penable(apb.Penable),
        .Pwrite(apb.Pwrite),
        .Pwdata(apb.Pwdata),
        .Prdata(apb.Prdata),
        .Pready(apb.Pready),
        
        // AXI Responses
        .bid(axi.bid),     .bresp(axi.bresp), .bvalid(axi.bvalid), .bready(axi.bready),
        .rid(axi.rid),     .rdata(axi.rdata), .rresp(axi.rresp),   .rlast(axi.rlast),
        .rvalid(axi.rvalid), .rready(axi.rready)
    );

endmodule