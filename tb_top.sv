import uvm_pkg::*;
import axi2apb_tb_pkg::*;
`include "uvm_macros.svh"

module tb_top;

    // Clock and Reset generation
    bit clk;
    bit resetn;

    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz clock
    end

    initial begin
        resetn = 0;
        #20 resetn = 1;
    end

    // Interface Instantiations
    axi_if axi_bus(.clk(clk), .resetn(resetn));
    apb_if apb_bus(.clock(clk)); 

    // DUT Instantiation
    axi2apb_bridge_top DUT (
        .axi (axi_bus.slave),   
        .apb (apb_bus.master)   
    );

    // UVM Setup
    initial begin
        // Pass the physical interfaces to the UVM database
        uvm_config_db#(virtual axi_if)::set(null, "*", "vif_axi", axi_bus);
        uvm_config_db#(virtual apb_if)::set(null, "*", "vif_apb", apb_bus);

        // Start the UVM test
        run_test("base_test");
    end

endmodule