# tempus-sta-lab — Static Timing Analysis lab for Cadence Tempus

A tiny, open (CC0) gate-level design with **netlist, Liberty libs, SPEF and SDC**,
ready to clone and analyze with Cadence Tempus. Built to teach timing paths,
constraints, and how to debug and fix **setup** and **hold** violations.

> The timing libraries and parasitics are **synthetic teaching data**
> (not a foundry PDK). Numbers are for learning, not for silicon.

---

## What is inside

```
tempus-sta-lab/
├── netlist/       baseline.v  setup_fixed.v  hold_fixed.v  both_fixed.v
├── spef/          one matching .spef per netlist
├── lib/           edu_slow.lib (setup corner)  edu_fast.lib (hold corner)
├── constraints/   demo.sdc
├── scripts/       run_tempus.tcl  explore.tcl  check_inputs.py  summarize.py
├── sim/           optional functional simulation (Icarus Verilog)
├── run_lab.sh     run ONE case
├── run_all.sh     run ALL cases + slack summary
└── reports/       created when you run (ignored by git)
```

Design `sta_demo`: three flip-flops on one clock `clk`.

```
din ─► u_launch ─┬─► u_s0 … u_s7 (8 buffers) ─► u_setup ─► dout     LONG path  → setup
                 └─► u_short ──(u_delay)──────► u_hold  ─► status   SHORT path → hold
```

| Variant       | Change                                      | What you should see            |
|---------------|---------------------------------------------|--------------------------------|
| `baseline`    | original                                    | setup fails (slow), hold fails (fast) |
| `setup_fixed` | long-path buffers upsized BUF_X1 → BUF_X4   | setup passes, hold still fails |
| `hold_fixed`  | delay cell DLY_X1 added on short path       | hold passes, setup still fails |
| `both_fixed`  | both changes                                | both pass                      |

---

## Step-by-step for students

### Step 0 — Open a terminal on the Linux machine that has Tempus

If you work from Windows/Mac, log in to the lab server first:

```bash
ssh <your_user>@<lab_server>
```

### Step 1 — Load the Cadence environment

Use the command your lab gives you. Typical examples (ask your instructor):

```bash
source /path/to/cadence_setup.sh        # or: module load tempus
which tempus                            # must print a path
```

If `which tempus` prints nothing, stop and ask the lab admin — nothing else will work.

### Step 2 — Clone the repository

```bash
cd ~
git clone https://github.com/<ORG_OR_USER>/tempus-sta-lab.git
cd tempus-sta-lab
```

No internet on the server? Ask your instructor for `tempus-sta-lab.bundle`, then:

```bash
git clone tempus-sta-lab.bundle tempus-sta-lab
cd tempus-sta-lab
```

### Step 3 — Make the scripts executable (only needed once)

```bash
chmod +x run_lab.sh run_all.sh sim/run_sim.sh scripts/*.py
```

### Step 4 — (Optional) Check the input files without Tempus

```bash
python3 scripts/check_inputs.py
```

Expected last line: `PASS (structural only; ...)`.

### Step 5 — Look at the inputs before running anything

```bash
cat netlist/baseline.v          # cells and connectivity
cat constraints/demo.sdc        # clock, I/O delays, uncertainty
less lib/edu_slow.lib           # cell delays, setup/hold tables   (q to quit)
less spef/baseline.spef         # wire R and C per net
```

### Step 6 — Run the baseline at the SLOW corner (setup check)

```bash
./run_lab.sh baseline slow
```

Reports appear in `reports/baseline_slow_T1.50/`.

### Step 7 — Read the reports in this order

```bash
cd reports/baseline_slow_T1.50
less tempus.log                 # 1. any ERROR / unresolved cell / SPEF warning?
less check_timing.rpt           # 2. unconstrained paths, missing clocks?
less annotated_parasitics.rpt   # 3. were all nets annotated from SPEF?
less setup_long_path.rpt        # 4. the long path: arrival, required, slack
less setup_top10.rpt            # 5. worst 10 setup paths
cd ../..
```

### Step 8 — Run the baseline at the FAST corner (hold check)

```bash
./run_lab.sh baseline fast
less reports/baseline_fast_T1.50/hold_short_path.rpt
```

### Step 9 — Experiment: slow the clock down

```bash
./run_lab.sh baseline slow 2.20
./run_lab.sh baseline fast 2.20
```

Question: setup improved — did hold change? Why not?

### Step 10 — Apply the fixes

```bash
./run_lab.sh setup_fixed slow
./run_lab.sh setup_fixed fast
./run_lab.sh hold_fixed  fast
./run_lab.sh hold_fixed  slow
./run_lab.sh both_fixed  slow
./run_lab.sh both_fixed  fast
```

Compare a path before/after, e.g.:

```bash
diff reports/baseline_slow_T1.50/setup_long_path.rpt \
     reports/setup_fixed_slow_T1.50/setup_long_path.rpt
```

### Step 11 — Slack summary of everything you ran

```bash
python3 scripts/summarize.py
```

(Or run every case at once with `./run_all.sh`.)

### Step 12 — Explore interactively

```bash
./run_lab.sh baseline slow --interactive
```

Tempus stays open at its prompt. Then type:

```tcl
source scripts/explore.tcl
report_timing -late -through [get_pins u_s3/Y]
help report_timing
exit
```

### Step 13 — Get updates from your instructor later

```bash
git pull
```

Your `reports/` folder is ignored by git, so `git pull` will not conflict with it.

---

## `run_lab.sh` reference

```
./run_lab.sh <variant> <corner> [period_ns] [--interactive] [--no-spef]
  variant : baseline | setup_fixed | hold_fixed | both_fixed
  corner  : slow | fast
  period  : clock period in ns (default 1.50)
  --interactive : stay in Tempus after the run
  --no-spef     : do not read SPEF (compare wire effect)
```

If your site launches Tempus differently, override the command:

```bash
TEMPUS_CMD="tempus -no_gui" ./run_lab.sh baseline slow
TEMPUS_CMD="tempus -nowin"  ./run_lab.sh baseline slow   # some older releases
```

Reports generated per case: `setup_long_path.rpt`, `hold_short_path.rpt`,
`setup_top10.rpt`, `hold_top10.rpt`, `input_setup.rpt`, `input_hold.rpt`,
`output_setup.rpt`, `output_hold.rpt`, `check_timing.rpt`,
`annotated_parasitics.rpt`, `clocks.rpt`, `violators.rpt`, `summary.rpt`, `tempus.log`.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `tempus not found in PATH` | Step 1: source the Cadence setup; check `which tempus` |
| License error in the log | Tool/licence problem — tell the lab admin |
| `Permission denied` on `./run_lab.sh` | `chmod +x run_lab.sh` or run `bash run_lab.sh ...` |
| `bad interpreter: /usr/bin/env^M` | File got Windows line endings: `sed -i 's/\r$//' *.sh` |
| `unknown command` / `invalid option` in log | Different Tempus release; run `help <command>` in Tempus and tell your instructor |
| `LAB-WARN: optional report ... unavailable` | Harmless: that extra report is not supported on your release |
| GUI / DISPLAY errors | Keep `-no_gui` (default) |
| Report empty | Read `tempus.log` from the top — a load step failed earlier |

## License

CC0 1.0 — public domain. See `LICENSE`.
