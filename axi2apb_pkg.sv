package axi2apb_pkg;

    // Command Payload Structure
    // Pushed by the AXI Slave, Popped by the APB Master
    typedef struct packed {
        logic [3:0]  id;       // AWID or ARID
        logic [31:0] addr;     // AWADDR or ARADDR
        logic [7:0]  len;      // AWLEN or ARLEN (Burst length)
        logic [2:0]  size;     // AWSIZE or ARSIZE (Bytes per beat)
        logic        is_write; // 1 = Write Command, 0 = Read Command
    } axi_cmd_t;

endpackage