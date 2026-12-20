# Asynchronous FIFO (Verilog)

FIFO for safe data transfer between two independent clock domains.

**Design:** depth 16, width 8 bits; Gray-code read/write pointers;
2-flop synchronizers for clock domain crossing; full/empty flag generation.

**Verification:** Vivado simulation, write clock 100 MHz, read clock 40 MHz;
tested fill-to-full, drain-to-empty and in-order data.

**Why Gray code:** only one bit changes per increment, so a pointer sampled
mid-transition in the other clock domain is off by at most one, never garbage.

**Tools:** Verilog, Vivado
