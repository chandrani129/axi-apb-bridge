`timescale 1ns/1ps
package axi2apb_tb_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // 1. Transaction Items
    `include "axi_transfer.sv"
    `include "apb_transfer.sv"

    // 2. Sequences and Sequencers
    `include "sequencers.sv"
    `include "axi_base_seq.sv"

    // 3. Drivers and Monitors
    `include "axi_driver.sv"
    `include "axi_monitor.sv"
    `include "apb_driver.sv"
    `include "apb_monitor.sv"

    // 4. Agents
    `include "axi_agent.sv"
    `include "apb_agent.sv"

    // 5. Scoreboard and Environment
    `include "axi2apb_scoreboard.sv"
    `include "axi2apb_env.sv"

    // 6. Tests
    `include "base_test.sv"

endpackage