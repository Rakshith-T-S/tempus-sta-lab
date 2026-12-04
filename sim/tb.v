`timescale 1ns/1ps
// CC0 1.0. Function-only check: dout and status equal din delayed by one cycle
// (two flops deep from din). Not a timing simulation.
module tb;
  reg clk = 0, din = 0;
  wire dout, status;
  reg prev = 0;
  integer i;
  sta_demo dut(.clk(clk), .din(din), .dout(dout), .status(status));
  always #5 clk = ~clk;
  initial begin
    repeat (2) begin @(posedge clk); #1; end
    prev = 0;
    for (i = 0; i < 32; i = i + 1) begin
      @(negedge clk); din = ((i*7 + i/3) % 2);
      @(posedge clk); #1;
      if (dout !== prev || status !== prev) begin
        $display("FAIL i=%0d dout=%b status=%b expected=%b", i, dout, status, prev);
        $fatal(1);
      end
      prev = din;
    end
    $display("PASS: function-only test");
    $finish;
  end
endmodule
