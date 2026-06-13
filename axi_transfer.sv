class axi_transfer extends uvm_sequence_item;
    // AXI Control Signals
    rand bit [3:0]  id;
    rand bit [31:0] addr;
    rand bit [7:0]  len;   // Burst length (0 to 255)
    rand bit [2:0]  size;  // Burst size (Bytes per beat)
    rand bit        is_write;

    // AXI Data Payload (Dynamic array to hold a full burst)
    rand bit [31:0] data[];

    `uvm_object_utils_begin(axi_transfer)
        `uvm_field_int(id, UVM_ALL_ON)
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(len, UVM_ALL_ON)
        `uvm_field_int(size, UVM_ALL_ON)
        `uvm_field_int(is_write, UVM_ALL_ON)
        `uvm_field_array_int(data, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "axi_transfer");
        super.new(name);
    endfunction
    
    // Constraint to ensure data array matches burst length (len + 1 beats)
    constraint data_size_c { data.size() == len + 1; }
endclass