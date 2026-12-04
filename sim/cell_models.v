// CC0 1.0. Zero-delay FUNCTIONAL models for simulation only. NOT for Tempus.
module BUF_X1(input A, output Y); assign Y = A; endmodule
module BUF_X4(input A, output Y); assign Y = A; endmodule
module DLY_X1(input A, output Y); assign Y = A; endmodule
module DFF_X1(input D, input CK, output reg Q);
  always @(posedge CK) Q <= D;
endmodule
