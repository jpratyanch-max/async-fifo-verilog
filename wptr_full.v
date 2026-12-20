// Write pointer (binary + Gray) and full flag, write clock domain
module wptr_full #(parameter ASIZE = 4)(
    input  wire             wclk, wrst_n, winc,
    input  wire [ASIZE:0]   wq2_rptr,   // synchronized Gray read pointer
    output reg              wfull,
    output wire [ASIZE-1:0] waddr,
    output reg  [ASIZE:0]   wptr        // Gray write pointer
);
    reg  [ASIZE:0] wbin;
    wire [ASIZE:0] wbinnext  = wbin + (winc & ~wfull);
    wire [ASIZE:0] wgraynext = (wbinnext >> 1) ^ wbinnext;
    // full: next Gray pointer equals read pointer with the two MSBs inverted
    wire wfull_val = (wgraynext == {~wq2_rptr[ASIZE:ASIZE-1], wq2_rptr[ASIZE-2:0]});

    assign waddr = wbin[ASIZE-1:0];

    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wbin, wptr, wfull} <= 0;
        else begin
            wbin  <= wbinnext;
            wptr  <= wgraynext;
            wfull <= wfull_val;
        end
endmodule
