interface apb_if(input logic clock);

    // 1. Signal Declarations
    logic [31:0] Paddr;
    logic        Pwrite;
    logic [3:0]  Pselx;
    logic        Penable;
    logic [31:0] Pwdata;
    logic [31:0] Prdata;
    logic        Pready;
    logic        Pslverr;

    // Clocking Block for the Monitor to prevent clock-edge race conditions
    clocking cb_mon @(posedge clock);
        default input #1step output #1ns;
        input Paddr, Pwrite, Pselx, Penable, Pwdata, Prdata, Pready, Pslverr;
    endclocking

    // 2. Modport for the DUT (Bridge acts as the APB Master)
    modport master (
        output Paddr, Pwrite, Pselx, Penable, Pwdata,
        input  Prdata, Pready, Pslverr
    );

    // 3. Modport for the APB Driver (UVM acts as the APB Slave responding to the bridge)
    modport APB_DR_MP (
        input  Paddr, Pwrite, Pselx, Penable, Pwdata,
        output Prdata, Pready, Pslverr
    );

    // 4. Modport for the APB Monitor (Updated to expose the stable clocking block)
    modport APB_MON_MP (
        clocking cb_mon
    );

endinterface