import axi2apb_pkg::*;

module apb_master_fsm (
    input  logic clk,
    input  logic resetn,

    // Command FIFO Interface
    input  axi_cmd_t current_cmd,
    input  logic     cmd_fifo_empty,
    output logic     cmd_fifo_pop,

    // Write Data FIFO Interface
    input  logic [31:0] wdata_in,
    input  logic        wdata_empty,
    output logic        wdata_pop,

    // APB Bus Interface
    output logic [31:0] Paddr,
    output logic [3:0]  Pselx,
    output logic        Penable,
    output logic        Pwrite,
    output logic [31:0] Pwdata,
    input  logic [31:0] Prdata,
    input  logic        Pready,

    // AXI Response Signals (B & R Channels)
    output logic [3:0]  bid,
    output logic [1:0]  bresp,
    output logic        bvalid,
    input  logic        bready,
    
    output logic [3:0]  rid,
    output logic [31:0] rdata,
    output logic [1:0]  rresp,
    output logic        rlast,
    output logic        rvalid,
    input  logic        rready
);

    typedef enum logic [3:0] {
        IDLE, 
        WRITE_SETUP, WRITE_ACCESS, 
        READ_SETUP, READ_ACCESS, 
        BURST_EVAL, 
        B_RESP, R_RESP
    } state_t;

    state_t state, next_state;
    logic [7:0]  burst_counter, next_burst_counter;
    logic [31:0] current_paddr, next_paddr;

    // Sequential Block
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state         <= IDLE;
            burst_counter <= 0;
            current_paddr <= 0;
        end else begin
            state         <= next_state;
            burst_counter <= next_burst_counter;
            current_paddr <= next_paddr;
        end
    end

    // Combinational Block
    always_comb begin
        next_state         = state;
        next_burst_counter = burst_counter;
        next_paddr         = current_paddr;
        
        cmd_fifo_pop = 1'b0;
        wdata_pop    = 1'b0;
        
        // APB Defaults
        Pselx   = 4'b0000;
        Penable = 1'b0;
        Pwrite  = 1'b0;
        Paddr   = current_paddr;
        Pwdata  = wdata_in; // Feed WDATA directly to APB
        
        // AXI Resp Defaults
        bvalid = 1'b0; bid = current_cmd.id; bresp = 2'b00;
        rvalid = 1'b0; rid = current_cmd.id; rresp = 2'b00; rlast = 1'b0; rdata = Prdata;

        case (state)
            IDLE: begin
                if (!cmd_fifo_empty) begin
                    next_burst_counter = current_cmd.len;
                    next_paddr         = current_cmd.addr;
                    if (current_cmd.is_write)
                        next_state = WRITE_SETUP;
                    else
                        next_state = READ_SETUP;
                end
            end

            WRITE_SETUP: begin
                if (!wdata_empty) begin
                    Pselx  = 4'b0001; // Assuming Peripheral 0
                    Pwrite = 1'b1;
                    next_state = WRITE_ACCESS;
                end
            end

            WRITE_ACCESS: begin
                Pselx   = 4'b0001;
                Pwrite  = 1'b1;
                Penable = 1'b1;
                if (Pready) begin
                    wdata_pop  = 1'b1;
                    next_state = BURST_EVAL;
                end
            end

            READ_SETUP: begin
                Pselx  = 4'b0001;
                Pwrite = 1'b0;
                next_state = READ_ACCESS;
            end

            READ_ACCESS: begin
                Pselx   = 4'b0001;
                Pwrite  = 1'b0;
                Penable = 1'b1;
                if (Pready) begin
                    next_state = R_RESP; // Must return Read data immediately to AXI
                end
            end
            
            R_RESP: begin
                rvalid = 1'b1;
                rlast  = (burst_counter == 0);
                if (rready) begin
                    if (burst_counter == 0) begin
                        cmd_fifo_pop = 1'b1;
                        next_state   = IDLE;
                    end else begin
                        next_burst_counter = burst_counter - 1;
                        next_paddr         = current_paddr + (1 << current_cmd.size);
                        next_state         = READ_SETUP;
                    end
                end
            end

            BURST_EVAL: begin
                if (burst_counter == 0) begin
                    next_state = B_RESP;
                end else begin
                    next_burst_counter = burst_counter - 1;
                    next_paddr         = current_paddr + (1 << current_cmd.size);
                    next_state         = WRITE_SETUP;
                end
            end

            B_RESP: begin
                bvalid = 1'b1;
                if (bready) begin
                    cmd_fifo_pop = 1'b1; 
                    next_state   = IDLE;
                end
            end
        endcase
    end
endmodule