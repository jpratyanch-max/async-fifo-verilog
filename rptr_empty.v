// Read pointer (binary + Gray) and empty flag, read clock domain
module rptr_empty #(parameter ASIZE = 4)(
    input  wire             rclk, rrst_n, rinc,
    input  wire [ASIZE:0]   rq2_wptr,   // synchronized Gray write pointer
    output reg              rempty,
    output wire [ASIZE-1:0] raddr,
    output reg  [ASIZE:0]   rptr        // Gray read pointer
);
    reg  [ASIZE:0] rbin;
    wire [ASIZE:0] rbinnext  = rbin + (rinc & ~rempty);
    wire [ASIZE:0] rgraynext = (rbinnext >> 1) ^ rbinnext;
    // empty: next Gray read pointer equals synchronized write pointer
    wire rempty_val = (rgraynext == rq2_wptr);

    assign raddr = rbin[ASIZE-1:0];

    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) begin
            {rbin, rptr} <= 0;
            rempty <= 1'b1;
        end else begin
            rbin   <= rbinnext;
            rptr   <= rgraynext;
            rempty <= rempty_val;
        end
endmodule
