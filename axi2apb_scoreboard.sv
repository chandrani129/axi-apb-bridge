class axi2apb_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(axi2apb_scoreboard)

    `uvm_analysis_imp_decl(_axi)
    `uvm_analysis_imp_decl(_apb)

    uvm_analysis_imp_axi #(axi_transfer, axi2apb_scoreboard) axi_export;
    uvm_analysis_imp_apb #(apb_transfer, axi2apb_scoreboard) apb_export;

    axi_transfer axi_write_q[$];
    axi_transfer axi_read_q[$];
    apb_transfer apb_write_q[$];
    apb_transfer apb_read_q[$];

    function new(string name, uvm_component parent);
        super.new(name, parent);
        axi_export = new("axi_export", this);
        apb_export = new("apb_export", this);
    endfunction

    function void write_axi(axi_transfer trans);
        if (trans.is_write) begin
            axi_write_q.push_back(trans);
            `uvm_info("SCB_IN_AXI", $sformatf("Queueing AXI WRITE Addr=0x%0h", trans.addr), UVM_LOW)
        end else begin
            axi_read_q.push_back(trans);
            `uvm_info("SCB_IN_AXI", $sformatf("Queueing AXI READ Addr=0x%0h", trans.addr), UVM_LOW)
        end
        check_transactions();
    endfunction

    function void write_apb(apb_transfer trans);
        if (trans.is_write) begin
            apb_write_q.push_back(trans);
            `uvm_info("SCB_IN_APB", $sformatf("Queueing APB WRITE Addr=0x%0h", trans.addr), UVM_LOW)
        end else begin
            apb_read_q.push_back(trans);
            `uvm_info("SCB_IN_APB", $sformatf("Queueing APB READ Addr=0x%0h", trans.addr), UVM_LOW)
        end
        check_transactions();
    endfunction

    virtual function void check_transactions();
        while (axi_write_q.size() > 0 && apb_write_q.size() > 0) begin
            axi_transfer ax = axi_write_q.pop_front();
            apb_transfer ap = apb_write_q.pop_front();
            compare_trans(ax, ap);
        end

        while (axi_read_q.size() > 0 && apb_read_q.size() > 0) begin
            axi_transfer ax = axi_read_q.pop_front();
            apb_transfer ap = apb_read_q.pop_front();
            compare_trans(ax, ap);
        end
    endfunction

    function void compare_trans(axi_transfer ax, apb_transfer ap);
        if (ax.addr !== ap.addr) begin
            `uvm_error("SCB_FAIL", $sformatf("Addr mismatch! AXI: 0x%0h, APB: 0x%0h", ax.addr, ap.addr))
        end
        if (ax.is_write !== ap.is_write) begin
            `uvm_error("SCB_FAIL", $sformatf("Dir mismatch! AXI Wr: %0d, APB Wr: %0d", ax.is_write, ap.is_write))
        end
        if (ax.data[0] !== ap.data) begin
            `uvm_error("SCB_FAIL", $sformatf("Data mismatch! AXI: 0x%0h, APB: 0x%0h", ax.data[0], ap.data))
        end
    endfunction
endclass