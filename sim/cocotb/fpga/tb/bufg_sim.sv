// Simulation-only ideal model; use the target FPGA vendor primitive for implementation.
module BUFG (input wire I, output wire O);
    assign O = I;
endmodule
