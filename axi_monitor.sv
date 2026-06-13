class axi_monitor extends uvm_monitor;
    `uvm_component_utils(axi_monitor)
    
    virtual axi_if vif;
    uvm_analysis_port #(axi_transfer) item_collected_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual axi_if)::get(this, "", "vif_axi", vif))
            `uvm_fatal("NO_VIF", "AXI virtual interface not found in axi_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        fork
            handle_axi_writes();
            handle_axi_reads();
        join
    endtask

    task handle_axi_writes();
        axi_transfer trans;
        forever begin
            @(posedge vif.clk);
            if (vif.monitor.awvalid && vif.monitor.awready) begin
                trans = axi_transfer::type_id::create("trans");
                trans.id       = vif.monitor.awid;
                trans.addr     = vif.monitor.awaddr;
                trans.len      = vif.monitor.awlen;
                trans.size     = vif.monitor.awsize;
                trans.is_write = 1;
                
                while (!(vif.monitor.wvalid && vif.monitor.wready)) begin
                    @(posedge vif.clk);
                end
                
                trans.data = new[1];
                trans.data[0] = vif.monitor.wdata;
                
                item_collected_port.write(trans);
            end
        end
    endtask

    task handle_axi_reads();
        axi_transfer trans;
        forever begin
            @(posedge vif.clk);
            if (vif.monitor.arvalid && vif.monitor.arready) begin
                trans = axi_transfer::type_id::create("trans");
                trans.id       = vif.monitor.arid;
                trans.addr     = vif.monitor.araddr;
                trans.len      = vif.monitor.arlen;
                trans.size     = vif.monitor.arsize;
                trans.is_write = 0;
                
                while (!(vif.monitor.rvalid && vif.monitor.rready)) begin
                    @(posedge vif.clk);
                end
                
                trans.data = new[1];
                trans.data[0] = vif.monitor.rdata;
                
                item_collected_port.write(trans);
            end
        end
    endtask
endclass