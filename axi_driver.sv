class axi_driver extends uvm_driver #(axi_transfer);
    `uvm_component_utils(axi_driver)
    
    // Virtual interface handle
    virtual axi_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual axi_if)::get(this, "", "vif_axi", vif)) begin
            `uvm_fatal("NO_VIF", "Virtual interface 'vif_axi' not found in axi_driver!")
        end
    endfunction

    task run_phase(uvm_phase phase);
        // Reset/Initialize AXI Master control outputs directly
        vif.awvalid <= 0;
        vif.wvalid  <= 0;
        vif.bready  <= 0;
        vif.arvalid <= 0;
        vif.rready  <= 0;

        // Wait for reset to clear
        @(posedge vif.clk);
        while (!vif.resetn) @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(req);
            
            if (req.is_write) begin
                drive_write_address(req);
                drive_write_data(req);
                wait_write_response();
            end else begin
                drive_read_address(req);
                wait_read_data();
            end
            
            seq_item_port.item_done();
        end
    endtask

    task drive_write_address(axi_transfer trans);
        vif.awid    <= trans.id;
        vif.awaddr  <= trans.addr;
        vif.awlen   <= trans.len;
        vif.awsize  <= trans.size;
        vif.awvalid <= 1;

        do begin
            @(posedge vif.clk);
        end while (!vif.awready);
        
        vif.awvalid <= 0;
    endtask

    task drive_write_data(axi_transfer trans);
        foreach (trans.data[i]) begin
            vif.wdata  <= trans.data[i];
            vif.wlast  <= (i == trans.data.size() - 1);
            vif.wvalid <= 1;

            do begin
                @(posedge vif.clk);
            end while (!vif.wready);
        end

        vif.wvalid <= 0;
        vif.wlast  <= 0;
    endtask

    task wait_write_response();
        vif.bready <= 1;
        do begin
            @(posedge vif.clk);
        end while (!vif.bvalid);
        vif.bready <= 0;
    endtask

    task drive_read_address(axi_transfer trans);
        vif.arid    <= trans.id;
        vif.araddr  <= trans.addr;
        vif.arlen   <= trans.len;
        vif.arsize  <= trans.size;
        vif.arvalid <= 1;

        do begin
            @(posedge vif.clk);
        end while (!vif.arready);

        vif.arvalid <= 0;
    endtask

    task wait_read_data();
        vif.rready <= 1;
        do begin
            @(posedge vif.clk);
        end while (!vif.rvalid);
        vif.rready <= 0;
    endtask
endclass