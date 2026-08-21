# F(A,B,C,D) = Σ(0,2,4,9) — Multi-Style Verilog Modeling

ECE 4102: VLSI Design & Nanotechnology Laboratory, KUET.

Implements and verifies the Boolean function `F(A,B,C,D) = Σ(0,2,4,9)` using four
Verilog modeling styles: Gate-Level, Dataflow, Behavioral, and Switch-Level (CMOS transistor).

## Boolean Simplification
From the K-map: **F = A'B'D' + A'C'D' + AB'C'D**

## Files
- `F_gate.v` — Gate-level model (and/or/not primitives)
- `F_data.v` — Dataflow model (continuous `assign`)
- `F_behav.v` — Behavioral model (`always`/`case`)
- `F_cmos_only.v` — Switch-level CMOS model (pmos/nmos transistor primitives)
- `tb.v` — Shared testbench; uncomment one `dut` instantiation at a time

## Verification
All four modules were simulated with Icarus Verilog against the full 16-row truth
table and cross-checked to produce identical output. F=1 only at minterms 0, 2, 4, 9.

**Note:** the switch-level (`F_cmos_only.v`) pull-up/pull-down networks required a
correction from the original draft — clause 3 (covering term `AB'C'D`) needed the
`C` signal (not its complement `~C`) to correctly implement the term's De Morgan
complement. Both the pull-down and pull-up stacks were updated to keep the
networks properly dual, and the fix was verified against the full truth table.

## How to Run
```
iverilog -o sim.out F_gate.v tb.v   # swap in whichever module you want to test
vvp sim.out
```
(Or paste into EDA Playground with Icarus Verilog as the simulator.)
