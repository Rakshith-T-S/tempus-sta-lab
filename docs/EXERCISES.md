# Lab exercises

For each case record: startpoint, endpoint, clock edges, clock-to-Q,
sum of cell delays, sum of net delays, setup/hold requirement, uncertainty,
arrival, required, slack.

1. **Read one setup path** — `baseline slow`, `setup_long_path.rpt`.
   Show: slack = required − arrival. Which three rows contribute most?
2. **Read one hold path** — `baseline fast`, `hold_short_path.rpt`.
   Show: slack = arrival − required. Why is the subtraction reversed?
3. **Period sweep** — run `baseline slow 2.20` and `baseline fast 2.20`.
   Setup improves by ~0.70 ns; hold does not change. Explain from equations.
4. **Constraints** — copy `constraints/demo.sdc`, change `set_input_delay -max`
   0.65 → 0.80. Which report changes? Which does not? (Restore afterwards.)
5. **Setup fix** — compare baseline vs `setup_fixed` long path row by row.
   Why did `u_launch` CK→Q get slightly slower? (bigger input cap of BUF_X4)
6. **Hold fix** — compare baseline vs `hold_fixed` short path at fast.
   Then look at the same path at slow: what did the delay cell cost in setup?
7. **Both fixed** — confirm both checks pass at both corners, no new violations,
   no unconstrained paths in `check_timing.rpt`.
8. **Wires** — `./run_lab.sh baseline slow --no-spef`; compare with SPEF run.
9. **Skew (interactive)** — `set_clock_latency 0.08 [get_pins u_hold/CK]`,
   `update_timing`, report hold on `u_hold/D`. Why did hold get worse?

Discussion: why is `set_false_path` not a fix? Why must SPEF be re-extracted
after a real buffer insertion? Why is one corner not signoff?
