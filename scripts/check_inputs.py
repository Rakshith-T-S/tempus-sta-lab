#!/usr/bin/env python3
"""CC0 1.0. Tool-free structural sanity checks (no Tempus needed).
Checks netlist<->SPEF connectivity, RC graph connectivity, cap totals and
Liberty table shapes. NOT a standards parser and NOT a timing analysis."""
from pathlib import Path
import re, sys
R = Path(__file__).resolve().parent.parent
errors = []
def need(ok, msg):
    if not ok: errors.append(msg)
for corner in ("slow", "fast"):
    s = (R/"lib"/f"edu_{corner}.lib").read_text()
    need(s.count("{") == s.count("}"), f"{corner}.lib: unbalanced braces")
    cells = set(re.findall(r"\bcell\s*\(\s*(\w+)\s*\)", s))
    need(cells == {"BUF_X1","BUF_X4","DLY_X1","DFF_X1"}, f"{corner}.lib: unexpected cells {cells}")
    for t in re.findall(r"values\s*\((.*?)\);", s, re.S):
        rows = re.findall(r'"([^"]+)"', t)
        need(len(rows) == 3 and all(len(r.split(",")) == 3 for r in rows), f"{corner}.lib: bad table shape")
    print(f"lib/edu_{corner}.lib: OK")
for v in ("baseline","setup_fixed","hold_fixed","both_fixed"):
    text = (R/"netlist"/f"{v}.v").read_text()
    exp = {}
    for typ, inst, pins in re.findall(r"^\s*(\w+)\s+(\w+)\s*\(([^;]*\.[^;]*)\);", text, re.M):
        for pin, net in re.findall(r"\.(\w+)\((\w+)\)", pins):
            exp.setdefault(net, set()).add(f"{inst}:{pin}")
    for p in ("clk","din","dout","status"): exp.setdefault(p, set()).add(p)
    spef = (R/"spef"/f"{v}.spef").read_text()
    seen = set()
    for name, total, body in re.findall(r"\*D_NET\s+(\S+)\s+([\d.eE+-]+)(.*?)\*END", spef, re.S):
        seen.add(name)
        conns = set(re.findall(r"\*[IP]\s+(\S+)\s+[IOB]", body.split("*CAP")[0]))
        need(conns == exp.get(name), f"{v}/{name}: SPEF *CONN differs from netlist")
        caps = [float(x) for x in re.findall(r"^\s*\d+\s+\S+\s+([\d.eE+-]+)\s*$", body.split("*CAP")[1].split("*RES")[0], re.M)]
        need(abs(sum(caps)-float(total)) < 1e-9, f"{v}/{name}: cap total mismatch")
        adj = {n:set() for n in conns}
        for a, b, r in re.findall(r"^\s*\d+\s+(\S+)\s+(\S+)\s+([\d.eE+-]+)\s*$", body.split("*RES")[1], re.M):
            need(a in adj and b in adj and float(r) > 0, f"{v}/{name}: bad resistor {a}-{b}")
            if a in adj and b in adj: adj[a].add(b); adj[b].add(a)
        start = next(iter(conns)); todo=[start]; got=set()
        while todo:
            n = todo.pop()
            if n not in got: got.add(n); todo += list(adj[n]-got)
        need(got == conns, f"{v}/{name}: RC network not connected")
    need(seen == set(exp), f"{v}: SPEF nets {seen ^ set(exp)} mismatch")
    print(f"netlist/{v}.v + spef/{v}.spef: {len(exp)} nets OK")
if errors:
    print("FAIL:\n  " + "\n  ".join(errors)); sys.exit(1)
print("PASS (structural only; Tempus load/annotation must still be checked).")
