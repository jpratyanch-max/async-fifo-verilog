// Dual-port memory: synchronous write, asynchronous read
module fifo_mem #(
    parameter DSIZE = 8,
    parameter ASIZE = 4
)(
    input  wire             wclk, wen,
    input  wire [ASIZE-1:0] waddr, raddr,
    input  wire [DSIZE-1:0] wdata,
    output wire [DSIZE-1:0] rdata
);
    reg [DSIZE-1:0] mem [0:(1<<ASIZE)-1];
    assign rdata = mem[raddr];
    always @(posedge wclk)
        if (wen) mem[waddr] <= wdata;
endmodule
