interface axi_if #(
    parameter AXI_ADDR_WIDTH = 32,
    parameter AXI_DATA_WIDTH = 32,
    parameter AXI_ID_WIDTH   = 4
) (
    input logic clk,
    input logic resetn
);

    // ==========================================
    // Signal Declarations
    // ==========================================

    // --- Write Address Channel (AW) ---
    logic [AXI_ID_WIDTH-1:0]   awid;
    logic [AXI_ADDR_WIDTH-1:0] awaddr;
    logic [7:0]                awlen;
    logic [2:0]                awsize;
    logic [1:0]                awburst;
    logic                      awvalid;
    logic                      awready;

    // --- Write Data Channel (W) ---
    logic [AXI_DATA_WIDTH-1:0]   wdata;
    logic [(AXI_DATA_WIDTH/8)-1:0] wstrb;
    logic                        wlast;
    logic                        wvalid;
    logic                        wready;

    // --- Write Response Channel (B) ---
    logic [AXI_ID_WIDTH-1:0]   bid;
    logic [1:0]                bresp;
    logic                      bvalid;
    logic                      bready;

    // --- Read Address Channel (AR) ---
    logic [AXI_ID_WIDTH-1:0]   arid;
    logic [AXI_ADDR_WIDTH-1:0] araddr;
    logic [7:0]                arlen;
    logic [2:0]                arsize;
    logic [1:0]                arburst;
    logic                      arvalid;
    logic                      arready;

    // --- Read Data Channel (R) ---
    logic [AXI_ID_WIDTH-1:0]   rid;
    logic [AXI_DATA_WIDTH-1:0] rdata;
    logic [1:0]                rresp;
    logic                      rlast;
    logic                      rvalid;
    logic                      rready;

    // ==========================================
    // Modport Declarations
    // ==========================================

    // Modport for the AXI Master (Your Bridge)
    modport master (
        input  clk, resetn,
        // AW Channel
        output awid, awaddr, awlen, awsize, awburst, awvalid,
        input  awready,
        // W Channel
        output wdata, wstrb, wlast, wvalid,
        input  wready,
        // B Channel
        input  bid, bresp, bvalid,
        output bready,
        // AR Channel
        output arid, araddr, arlen, arsize, arburst, arvalid,
        input  arready,
        // R Channel
        input  rid, rdata, rresp, rlast, rvalid,
        output rready
    );

    // Modport for the AXI Slave (What your bridge talks to)
    modport slave (
        input  clk, resetn,
        // AW Channel
        input  awid, awaddr, awlen, awsize, awburst, awvalid,
        output awready,
        // W Channel
        input  wdata, wstrb, wlast, wvalid,
        output wready,
        // B Channel
        output bid, bresp, bvalid,
        input  bready,
        // AR Channel
        input  arid, araddr, arlen, arsize, arburst, arvalid,
        output arready,
        // R Channel
        output rid, rdata, rresp, rlast, rvalid,
        input  rready
    );

    // Modport for passive monitoring (Used by the UVM Monitor)
    modport monitor (
        input clk, resetn,
        input awid, awaddr, awlen, awsize, awburst, awvalid, awready,
        input wdata, wstrb, wlast, wvalid, wready,
        input bid, bresp, bvalid, bready,
        input arid, araddr, arlen, arsize, arburst, arvalid, arready,
        input rid, rdata, rresp, rlast, rvalid, rready
    );

endinterface