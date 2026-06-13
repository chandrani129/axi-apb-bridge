class apb_transfer extends uvm_sequence_item;
    bit [31:0] addr;
    bit [31:0] data;
    bit        is_write;

    `uvm_object_utils_begin(apb_transfer)
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
        `uvm_field_int(is_write, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "apb_transfer");
        super.new(name);
    endfunction
endclass