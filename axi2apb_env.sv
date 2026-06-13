class axi2apb_env extends uvm_env;
    `uvm_component_utils(axi2apb_env)

    axi_agent           m_axi_agent; 
    apb_agent           m_apb_agent; 
    axi2apb_scoreboard  m_scoreboard;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_axi_agent  = axi_agent::type_id::create("m_axi_agent", this);
        m_apb_agent  = apb_agent::type_id::create("m_apb_agent", this);
        m_scoreboard = axi2apb_scoreboard::type_id::create("m_scoreboard", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        m_axi_agent.monitor.item_collected_port.connect(m_scoreboard.axi_export);
        m_apb_agent.monitor.item_collected_port.connect(m_scoreboard.apb_export);
    endfunction
endclass