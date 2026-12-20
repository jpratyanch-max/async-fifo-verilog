// Asynchronous FIFO: top level
// DSIZE = data width, ASIZE = address width (depth = 2**ASIZE)
module async_fifo #(
    parameter DSIZE = 8,
    parameter ASIZE = 4
)(
    input  wire             wclk, wrst_n, winc,
    input  wire [DSIZE-1:0] wdata,
    output wire             wfull,
    input  wire             rclk, rrst_n, rinc,
    output wire [DSIZE-1:0] rdata,
    output wire             rempty
);
    wire [ASIZE-1:0] waddr, raddr;
    wire [ASIZE:0]   wptr, rptr, wq2_rptr, rq2_wptr;

    // read pointer -> write clock domain
    sync_2ff #(ASIZE+1) u_sync_r2w (.clk(wclk), .rst_n(wrst_n), .d(rptr), .q(wq2_rptr));
    // write pointer -> read clock domain
    sync_2ff #(ASIZE+1) u_sync_w2r (.clk(rclk), .rst_n(rrst_n), .d(wptr), .q(rq2_wptr));

    fifo_mem #(DSIZE, ASIZE) u_mem (
        .wclk(wclk), .wen(winc & ~wfull), .waddr(waddr), .wdata(wdata),
        .raddr(raddr), .rdata(rdata));

    wptr_full #(ASIZE) u_wptr (
        .wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wq2_rptr(wq2_rptr),
        .wfull(wfull), .waddr(waddr), .wptr(wptr));

    rptr_empty #(ASIZE) u_rptr (
        .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rq2_wptr(rq2_wptr),
        .rempty(rempty), .raddr(raddr), .rptr(rptr));
endmodule
