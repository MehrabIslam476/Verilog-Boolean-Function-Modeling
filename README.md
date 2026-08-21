# Multi-Level Verilog Implementation & CMOS Design of Boolean Function F(A,B,C,D) = Σ(0,2,4,9)

[![HDL](https://img.shields.io/badge/Language-Verilog%20HDL-blue?logo=verilog&logoColor=white)](#)
[![Simulation](https://img.shields.io/badge/Simulator-Icarus%20Verilog%20%2F%20EDA%20Playground-green)](#)
[![Domain](https://img.shields.io/badge/Domain-VLSI%20Design%20%26%20Nanotechnology-orange)](#)
[![Modeling](https://img.shields.io/badge/Styles-Gate%20%7C%20Dataflow%20%7C%20Behavioral%20%7C%20Switch--Level-red)](#)

A comprehensive digital VLSI project designing, simplifying, and verifying the 4-variable Boolean logic function **$F(A,B,C,D) = \Sigma(0, 2, 4, 9)$** across four distinct abstraction layers in **Verilog HDL**: **Gate-Level**, **Dataflow**, **Behavioral**, and **Switch-Level CMOS (Transistor Level)**.

---

## Table of Contents
- [Boolean Analysis & K-Map Simplification](#boolean-analysis--k-map-simplification)
- [Multi-Style Verilog Modeling Architecture](#multi-style-verilog-modeling-architecture)
- [Transistor-Level CMOS Circuit Design](#transistor-level-cmos-circuit-design)
- [Verilog Source Modules](#verilog-source-modules)
- [Verification & Testbench Execution](#verification--testbench-execution)
- [How to Run on EDA Playground / Local Icarus Verilog](#how-to-run-on-eda-playground--local-icarus-verilog)
- [Academic Context & Attribution](#academic-context--attribution)

---

## Boolean Analysis & K-Map Simplification

Given the minterm set:
$$F(A,B,C,D) = \sum m(0, 2, 4, 9)$$

### Truth Table (Minterms where $F = 1$)
| $A$ | $B$ | $C$ | $D$ | Minterm | $F$ |
| :---: | :---: | :---: | :---: | :---: | :---: |
| 0 | 0 | 0 | 0 | $m_0$ | **1** |
| 0 | 0 | 1 | 0 | $m_2$ | **1** |
| 0 | 1 | 0 | 0 | $m_4$ | **1** |
| 1 | 0 | 0 | 1 | $m_9$ | **1** |
| \multicolumn{4}{|c|}{All other 12 input combinations} | $m_x$ | **0** |

### 4-Variable Karnaugh Map (K-Map)
```text
  AB \ CD |  00   01   11   10  
 -------------------------------
    00    |  [1]   0    0   [1]   --> Group 1 (m0, m2): A'B'D'
    01    |  [1]   0    0    0    --> Group 2 (m0, m4): A'C'D'
    11    |   0    0    0    0  
    10    |   0   [1]   0    0    --> Group 3 (m9): AB'C'D
```

**Minimized Sum of Products (SOP):**
$$F = \overline{A}\,\overline{B}\,\overline{D} + \overline{A}\,\overline{C}\,\overline{D} + A\,\overline{B}\,\overline{C}\,D$$

---

## Multi-Style Verilog Modeling Architecture

1. **Gate-Level (`F_gate`):** Structural description utilizing primitive logic gates (`and`, `or`, `not`) mapping directly to the schematic.
2. **Dataflow (`F_data`):** Continuous assignment (`assign`) implementing the reduced Boolean algebraic equation.
3. **Behavioral (`F_behav`):** Procedural abstraction using `always @(*)` and `case` constructs mapping truth-table states directly.
4. **Switch-Level CMOS (`F_cmos_only`):** Transistor-level schematic utilizing discrete `pmos` pull-up networks (PUN) connected to `supply1` (VDD) and `nmos` pull-down networks (PDN) connected to `supply0` (VSS).

---

## Transistor-Level CMOS Circuit Design

The complementary CMOS topology is derived directly from the dual networks:

* **Pull-Down Network (PDN - nMOS):** Implements $F'$:
  $$F' = (A + B + D)(A + C + D)(\overline{A} + B + C + \overline{D})$$
  Composed of parallel-series branches connecting node $F$ to ground (`VSS`).
* **Pull-Up Network (PUN - pMOS):** Implements the dual pull-up stacks charging output node $F$ to `VDD`.
* **Static Inverters:** Built using complementary pairs (`pmos` / `nmos`) to generate inverted rails $\overline{A}, \overline{C}, \overline{D}$.

---

## Verilog Source Modules

### 1. Gate-Level Modeling
```verilog
module F_gate(input A, B, C, D, output F);
    wire nA, nB, nC, nD, t1, t2, t3;

    not (nA, A);
    not (nB, B);
    not (nC, C);
    not (nD, D);

    and (t1, nA, nB, nD);      // A'B'D'
    and (t2, nA, nC, nD);      // A'C'D'
    and (t3, A, nB, nC, D);    // AB'C'D

    or (F, t1, t2, t3);        // F = t1 + t2 + t3
endmodule
```

### 2. Dataflow Modeling
```verilog
module F_data(input A, B, C, D, output F);
    assign F = (~A & ~B & ~D)      // A'B'D'
             | (~A & ~C & ~D)      // A'C'D'
             | ( A & ~B & ~C & D); // AB'C'D
endmodule
```

### 3. Behavioral Modeling
```verilog
module F_behav(input A, B, C, D, output reg F);
    always @(*) begin
        case ({A, B, C, D})
            4'b0000, // m0
            4'b0010, // m2
            4'b0100, // m4
            4'b1001: // m9
                F = 1'b1;
            default:
                F = 1'b0;
        endcase
    end
endmodule
```

### 4. Switch-Level CMOS Modeling
```verilog
module F_cmos_only(input A, B, C, D, output F);
    supply1 VDD;
    supply0 VSS;

    // Complement Generation
    wire nA, nC, nD;
    pmos (nA, VDD, A); nmos (nA, VSS, A);
    pmos (nC, VDD, C); nmos (nC, VSS, C);
    pmos (nD, VDD, D); nmos (nD, VSS, D);

    // Pull-Up Network (pMOS)
    wire s1a, s1b, s2a, s2b, s3a, s3b, s3c;

    pmos (s1a, VDD, A);
    pmos (s1b, s1a, B);
    pmos (F,   s1b, D);

    pmos (s2a, VDD, A);
    pmos (s2b, s2a, C);
    pmos (F,   s2b, D);

    pmos (s3a, VDD, nA);
    pmos (s3b, s3a, B);
    pmos (s3c, s3b, C);
    pmos (F,   s3c, nD);

    // Pull-Down Network (nMOS)
    wire n1, n2;

    nmos (F, n1, A);
    nmos (F, n1, B);
    nmos (F, n1, D);

    nmos (n1, n2, A);
    nmos (n1, n2, C);
    nmos (n1, n2, D);

    nmos (n2, VSS, nA);
    nmos (n2, VSS, B);
    nmos (n2, VSS, C);
    nmos (n2, VSS, nD);
endmodule
```

---

## Verification & Testbench Execution

A single parameterized testbench applies all $2^4 = 16$ input combinations ($0000_2$ to $1111_2$) sequentially to verify truth-table alignment and waveform dumps:

```verilog
module tb;
    reg A, B, C, D;
    wire F;

    // Instantiate Device Under Test (DUT)
    F_cmos_only dut(.A(A), .B(B), .C(C), .D(D), .F(F));

    integer i;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        $display("A B C D | F");
        for (i = 0; i < 16; i = i + 1) begin
            {A, B, C, D} = i[3:0];
            #5;
            $display("%b %b %b %b | %b", A, B, C, D, F);
        end
        $finish;
    end
endmodule
```

### Simulation Output Matrix
```text
A B C D | F
0 0 0 0 | 1   <-- m0
0 0 0 1 | 0
0 0 1 0 | 1   <-- m2
0 0 1 1 | 0
0 1 0 0 | 1   <-- m4
0 1 0 1 | 0
0 1 1 0 | 0
0 1 1 1 | 0
1 0 0 0 | 0
1 0 0 1 | 1   <-- m9
1 0 1 0 | 0
1 0 1 1 | 0
1 1 0 0 | 0
1 1 0 1 | 0
1 1 1 0 | 0
1 1 1 1 | 0
```

---

## How to Run on EDA Playground / Local Icarus Verilog

### Option 1: EDA Playground (Browser)
1. Navigate to [EDA Playground](https://www.edaplayground.com/).
2. Paste the module definitions into `design.sv` and the testbench into `testbench.sv`.
3. Under **Tools & Simulators**, select **Icarus Verilog 0.10.0** (or higher).
4. Check **Open EPWave after run** to view signal waveforms.
5. Click **Run**.

### Option 2: Local CLI (Icarus Verilog & GTKWave)
```bash
# Compile design and testbench
iverilog -o sim_output.vvp design.v tb.v

# Execute simulation
vvp sim_output.vvp

# View VCD waveform
gtkwave dump.vcd
```

---

## Academic Context & Attribution
- **Name:** Mehrab Islam
- **Course:** ECE 4102: VLSI Design & Nanotechnology Laboratory [cite: 21]
- **Institution:** Department of Electronics and Communication Engineering (ECE), Khulna University of Engineering & Technology (KUET) [cite: 21]
