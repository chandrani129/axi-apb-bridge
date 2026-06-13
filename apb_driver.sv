class apb_driver extends uvm_driver #(apb_transfer);
    `uvm_component_utils(apb_driver)
    
    // Virtual interface handle
    virtual apb_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual apb_if)::get(this, "", "vif_apb", vif)) begin
            `uvm_fatal("NO_VIF", "Virtual interface 'vif_apb' not found in apb_driver!")
        end
    endfunction

    task run_phase(uvm_phase phase);
        // Initialize reactive signals directly
        vif.Pready  <= 0;
        vif.Prdata  <= 0;
        vif.Pslverr <= 0;

        forever begin
            @(posedge vif.clock);
            if (vif.Pselx != 4'b0000 && vif.Penable) begin
                vif.Pready <= 1;
                
                if (!vif.Pwrite) begin
                    vif.Prdata <= $urandom; 
                end else begin
                    `uvm_info("APB_DRV", $sformatf("Captured Write: Addr=0x%0h, Data=0x%0h", 
                              vif.Paddr, vif.Pwdata), UVM_HIGH)
                end
                
                @(posedge vif.clock);
                vif.Pready <= 0;
            end
        end
    endtask
endclass