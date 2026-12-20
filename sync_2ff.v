// Two-flop synchronizer for clock domain crossing
module sync_2ff #(parameter W = 5)(
    input  wire         clk, rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    reg [W-1:0] q1;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) {q, q1} <= 0;
        else        {q, q1} <= {q1, d};
endmodule
