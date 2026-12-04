// CC0 1.0. Educational gate-level netlist, variant: hold_fixed
// Cells come from lib/edu_*.lib (synthetic timing).
module sta_demo (clk, din, dout, status);
  input clk;
  input din;
  output dout;
  output status;
  wire hold_fix, long_n0, long_n1, long_n2, long_n3, long_n4, long_n5, long_n6, long_n7, q_hold, q_launch, q_setup, short_n;

  DFF_X1 u_launch (.D(din), .CK(clk), .Q(q_launch));
  DFF_X1 u_setup (.D(long_n7), .CK(clk), .Q(q_setup));
  DFF_X1 u_hold (.D(hold_fix), .CK(clk), .Q(q_hold));
  BUF_X1 u_s0 (.A(q_launch), .Y(long_n0));
  BUF_X1 u_s1 (.A(long_n0), .Y(long_n1));
  BUF_X1 u_s2 (.A(long_n1), .Y(long_n2));
  BUF_X1 u_s3 (.A(long_n2), .Y(long_n3));
  BUF_X1 u_s4 (.A(long_n3), .Y(long_n4));
  BUF_X1 u_s5 (.A(long_n4), .Y(long_n5));
  BUF_X1 u_s6 (.A(long_n5), .Y(long_n6));
  BUF_X1 u_s7 (.A(long_n6), .Y(long_n7));
  BUF_X4 u_short (.A(q_launch), .Y(short_n));
  DLY_X1 u_delay (.A(short_n), .Y(hold_fix));
  BUF_X1 u_out (.A(q_setup), .Y(dout));
  BUF_X1 u_status (.A(q_hold), .Y(status));
endmodule
