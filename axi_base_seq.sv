class axi_base_seq extends uvm_sequence #(axi_transfer);
    `uvm_object_utils(axi_base_seq)

    function new(string name = "axi_base_seq");
        super.new(name);
    endfunction

    task body();
        axi_transfer req;
        
        // Generate 5 random write bursts
        repeat(5) begin
            req = axi_transfer::type_id::create("req");
            
            start_item(req);
            
            // Randomize the item with constraints
            if (!req.randomize() with {
                is_write == 1;
                len inside {[0:7]};     // Burst length between 1 and 8 beats
                size == 3'b010;         // 4 bytes per beat
            }) begin
                `uvm_error("SEQ", "Randomization failed")
            end
            
            finish_item(req);
        end
    endtask
endclass