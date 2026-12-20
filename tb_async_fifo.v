`timescale 1ns/1ps
// Self-checking testbench: write 100 MHz, read 40 MHz
module tb_async_fifo;
    localparam DSIZE = 8, ASIZE = 4, DEPTH = 1 << ASIZE;

    reg              wclk = 0, rclk = 0, wrst_n = 0, rrst_n = 0, winc = 0, rinc = 0;
    reg  [DSIZE-1:0] wdata = 0;
    wire [DSIZE-1:0] rdata;
    wire             wfull, rempty;

    async_fifo #(DSIZE, ASIZE) dut (.*);

    always #5    wclk = ~wclk;   // 100 MHz
    always #12.5 rclk = ~rclk;   // 40 MHz

    // reference model
    reg [DSIZE-1:0] model [0:1023];
    integer wr_cnt = 0, rd_cnt = 0, errors = 0;

    task write_word(input [DSIZE-1:0] d);
        begin
            @(negedge wclk);
            while (wfull) @(negedge wclk);
            wdata = d; winc = 1;
            @(negedge wclk); winc = 0;
            model[wr_cnt] = d; wr_cnt = wr_cnt + 1;
        end
    endtask

    task read_word;
        begin
            @(negedge rclk);
            while (rempty) @(negedge rclk);
            if (rdata !== model[rd_cnt]) begin
                $display("ERROR at read %0d: got %h, expected %h", rd_cnt, rdata, model[rd_cnt]);
                errors = errors + 1;
            end
            rinc = 1; @(negedge rclk); rinc = 0;
            rd_cnt = rd_cnt + 1;
        end
    endtask

    integer i;
    initial begin
        $dumpfile("async_fifo.vcd"); $dumpvars(0, tb_async_fifo);
        #40 wrst_n = 1; rrst_n = 1;

        // Test 1: write until full
        for (i = 0; i < DEPTH; i = i + 1) write_word($random);
        repeat (4) @(posedge wclk);
        if (wfull) $display("PASS: full flag set after %0d writes", DEPTH);
        else begin $display("ERROR: full flag not set"); errors = errors + 1; end

        // Test 2: write while full is blocked (no data lost)
        @(negedge wclk); wdata = 8'hFF; winc = 1; @(negedge wclk); winc = 0;

        // Test 3: read until empty, checking order
        for (i = 0; i < DEPTH; i = i + 1) read_word;
        repeat (4) @(posedge rclk);
        if (rempty) $display("PASS: empty flag set after %0d reads", DEPTH);
        else begin $display("ERROR: empty flag not set"); errors = errors + 1; end

        // Test 4: simultaneous random writes and reads
        fork
            for (i = 0; i < 200; i = i + 1) write_word($random);
            repeat (200) read_word;
        join

        if (errors == 0) $display("TEST PASSED: %0d words written, %0d read, data in order", wr_cnt, rd_cnt);
        else             $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
