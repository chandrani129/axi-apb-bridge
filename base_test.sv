class base_test extends uvm_test;
    `uvm_component_utils(base_test)

    axi2apb_env m_env;

    function new(string name = "base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_env = axi2apb_env::type_id::create("m_env", this);
    endfunction

    task run_phase(uvm_phase phase);
        axi_base_seq open_seq;
        
        phase.raise_objection(this);
        
        open_seq = axi_base_seq::type_id::create("open_seq");
        open_seq.start(m_env.m_axi_agent.sequencer);
        
        #500;
        
        phase.drop_objection(this);
    endtask
endclass