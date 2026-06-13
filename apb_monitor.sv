class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)
    
    virtual apb_if vif;
    uvm_analysis_port #(apb_transfer) item_collected_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual apb_if)::get(this, "", "vif_apb", vif))
            `uvm_fatal("NO_VIF", "APB virtual interface not found in apb_monitor")
    endfunction

    task run_phase(uvm_phase phase);
        apb_transfer trans;
        forever begin
            @(vif.cb_mon); 
            if ((|vif.cb_mon.Pselx) && vif.cb_mon.Penable && vif.cb_mon.Pready) begin
                trans = apb_transfer::type_id::create("trans");
                trans.addr     = vif.cb_mon.Paddr;
                trans.is_write = vif.cb_mon.Pwrite;
                trans.data     = (vif.cb_mon.Pwrite) ? vif.cb_mon.Pwdata : vif.cb_mon.Prdata;
                item_collected_port.write(trans);
            end
        end
    endtask
endclass