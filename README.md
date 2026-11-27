# FMDHS – Assignment 1: AGV shuttle cell

Model checking (nuXmv) and GR(1) synthesis (gr1c) of the fleet manager of the AGV shuttle cell.

Course: Formal Methods for Analysis and Synthesis of Discrete and Hybrid Systems
Author: Tommaso Bellè (VR564554)

## Structure

```
nuxmv/
  agv.smv               final model: plant, environment, repaired fleet manager, properties (delivered)
  agv_original.smv      original design of the integrator, without repairs
  plant_validation.smv  plant with an unconstrained fleet manager, validation properties
  check.sh              runs nuXmv and prints a sorted table of the results
  cmds.txt              nuXmv commands used by check.sh
  traces/               counterexamples saved with show_traces
    original/           original design
    fix4/, fix6/        intermediate designs during the repairs
    bmc/                BMC counterexample (Part 2.5)
    first_run/          first run, before the non-vacuity checks
gr1c/
  corridor.spc          GR(1) specification of the corridor manager (delivered)
  corridor_noA1.spc     same specification without assumption A1
  corridor_noA2.spc     same specification without assumption A2
  strategy.json/.dot/.pdf   synthesised strategy
  strategy_noA2.json    strategy synthesised without A2
report/
  report.tex, report.pdf    report (delivered as PDF)
```

## How to run

```
cd nuxmv
./check.sh
./check.sh agv_original.smv
./check.sh plant_validation.smv
```

```
cd gr1c
gr1c -r corridor.spc
gr1c -t json -o strategy.json corridor.spc
```

## Results

- `agv.smv`: 28/28 properties as expected (R1–R10 hold under the assumption A1).
- `plant_validation.smv`: 20/20 properties as expected.
- `corridor.spc`: realisable; without A1 unrealisable, without A2 realisable.

The assignment text and the system specification are course material and are not included.
