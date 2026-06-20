# Low-Power ALU Design using Verilog

An 8-bit Arithmetic Logic Unit (ALU) implemented in Verilog with **operand isolation**
for low-power RTL design, verified through self-checking simulation and open-source
logic synthesis (Yosys).

---

## 📌 Problem Statement

ALUs are among the most frequently active blocks in a processor datapath. Unnecessary
switching activity during idle cycles wastes dynamic power. This project implements and
verifies an **operand isolation** technique to reduce unnecessary toggling when the ALU
is not actively needed — a low-power RTL design concept widely used in real processors,
microcontrollers, and IoT chips.

---

## 🧠 VLSI Concepts Used

- Combinational ALU design
- Opcode-based operation selection
- Flag generation (Zero, Carry, Overflow, Negative)
- Low-power operand isolation technique
- RTL simulation and logic synthesis flow
- Gate-level cell utilization analysis

---

## ⚙️ Supported Operations

| Opcode | Operation     | Description        |
|--------|---------------|---------------------|
| 0000   | ADD           | A + B               |
| 0001   | SUB           | A − B               |
| 0010   | AND           | A & B               |
| 0011   | OR            | A \| B              |
| 0100   | XOR           | A ^ B               |
| 0101   | NOT A         | ~A                  |
| 0110   | Shift Left    | A << 1              |
| 0111   | Shift Right   | A >> 1              |
| 1000   | Increment A   | A + 1               |
| 1001   | Decrement A   | A − 1               |
| 1010   | Compare A, B  | Sets flags only     |

### Flags

| Flag | Meaning | Set when |
|------|---------|----------|
| Zero (Z) | Result is 0 | `result == 0` |
| Carry (C) | Unsigned overflow/borrow | Carry-out of MSB |
| Overflow (V) | Signed overflow | Sign of result inconsistent with operand signs |
| Negative (N) | Result is negative | `result[MSB] == 1` |

---

## 🏗️ Architecture

```
Input Operands (A, B)
      ↓
Opcode Selection (4-bit opcode)
      ↓
Enable Check → Low-Power Operand Isolation
      ↓
Arithmetic / Logic Operation (combinational)
      ↓
ALU Output (result)
      ↓
Flag Generation (Z, C, V, N)
      ↓
Simulation / Synthesis Verification
```

See `images/architecture_diagram.png` for the full block diagram.

---

## 🔋 Low-Power Technique: Operand Isolation

When `enable = 0`, operand inputs `A` and `B` are forced to constant `0` before reaching
the arithmetic/logic blocks. Freezing the inputs prevents unnecessary switching activity
in the downstream combinational logic, directly reducing dynamic power
(P ∝ switching activity × capacitance × V² × frequency).

This is a standard RTL-level low-power design technique used in real processors and
low-power embedded chips, implemented and verified at the design stage of this project.

**Note:** This demonstrates the technique conceptually at RTL level. Real silicon power
savings additionally depend on backend synthesis, gate-level activity data, and physical
implementation — covered further in `docs/project_report.md`.

---

## 🛠️ Tools Used

- Verilog HDL
- Yosys (open-source logic synthesis and gate-level utilization analysis)
- EDA Playground / Icarus Verilog (functional simulation)
- GTKWave (waveform viewing)
- Xilinx Vivado (optional — for FPGA-specific synthesis, utilization, and power reports)

---

## 📁 Folder Structure

```
Low-Power-ALU-Verilog/
├── rtl/
│   └── alu.v                   # Synthesizable ALU design
├── tb/
│   └── tb_alu.v                 # Self-checking testbench
├── constraints/
│   └── alu_constraints.xdc      # FPGA pin mapping (optional)
├── simulation/
│   └── sim_log.txt              # Simulation console log
├── waveforms/
│   └── alu_waveform.png         # Waveform screenshots
├── reports/
│   ├── synthesis_report.txt
│   ├── utilization_report.txt
│   └── power_report.txt
├── images/
│   └── architecture_diagram.png
├── docs/
│   └── project_report.md        # Full written report
├── README.md
└── .gitignore
```

---

## ▶️ How to Simulate

### Option 1: EDA Playground (no install required)
1. Go to [edaplayground.com](https://www.edaplayground.com)
2. Paste `rtl/alu.v` into the **Design** panel
3. Paste `tb/tb_alu.v` into the **Testbench** panel
4. Select simulator: **Icarus Verilog 12 (4-state)**
5. Check **"Open EPWave after run"**
6. Click **Run** and review the PASS/FAIL console output

### Option 2: Vivado
1. Create a new project → Add `alu.v` as a design source, `tb_alu.v` as a simulation source
2. Flow Navigator → SIMULATION → **Run Behavioral Simulation**
3. Inspect the waveform in the built-in viewer

### Option 3: ModelSim
```
vlib work
vlog rtl/alu.v tb/tb_alu.v
vsim tb_alu
add wave -r /*
run -all
```

### Option 4: Local simulation (Icarus Verilog + GTKWave)
```bash
iverilog -o sim_out rtl/alu.v tb/tb_alu.v
vvp sim_out > simulation/sim_log.txt
gtkwave alu_waveform.vcd
```

---

## 📊 Sample Waveform

See `waveforms/alu_waveform.png`

The waveform demonstrates:
- Correct `result` output for each opcode
- Correct flag behavior (Z, C, V, N) across normal and edge cases
- `result` forced to 0 when `enable = 0`, proving operand isolation works

---

## 📈 Synthesis Report

Synthesis was performed using **Yosys**, an open-source logic synthesis tool:

```bash
yosys -p "read_verilog rtl/alu.v; synth -top low_power_alu; stat" > reports/synthesis_report.txt
```

**Result: synthesis completed with 0 errors and 0 problems reported.**

### Gate-Level Utilization Summary

| Metric | Count |
|---|---|
| Total cells | 401 |
| Total wires | 399 |
| Public wire bits (I/O + named signals) | 33 |
| Design inputs (gate-level netlist) | 21 |
| Design outputs (gate-level netlist) | 11 |

### Cell Type Breakdown

| Gate Type | Count |
|---|---|
| ANDNOT | 183 |
| OR | 107 |
| AND | 25 |
| XOR | 32 |
| NOR | 22 |
| NOT | 8 |
| ORNOT | 8 |
| XNOR | 6 |
| NAND | 10 |

**Key observation:** No flip-flop (`$_DFF_`) cells appear in the synthesized netlist,
confirming the ALU is purely **combinational** as designed — no clock is required for
correct operation, consistent with the intended architecture.

The 21 synthesized inputs correspond to `A[7:0]` + `B[7:0]` + `opcode[3:0]` + `enable`
(8+8+4+1 = 21), matching the design's port list exactly, confirming the netlist reflects
the full intended interface.

Full raw log: `reports/synthesis_report.txt`

> **Note on Vivado:** Xilinx Vivado can additionally be used to generate FPGA-specific
> (LUT/FF) utilization reports and power estimates if synthesis is targeted at a specific
> FPGA part. This project uses Yosys for technology-independent synthesis verification;
> Vivado synthesis is documented as an optional extension in `docs/project_report.md`.

---

## 🔋 Power Analysis

This project demonstrates the **operand isolation** low-power technique at the RTL
design level (see `rtl/alu.v` — operands are gated to 0 when `enable = 0`), and this
is verified functionally via simulation (waveform shows `result` held at 0 when disabled).

Quantitative power estimation (mW-level numbers) requires a tool with a power analysis
engine and switching-activity data, such as Xilinx Vivado's `report_power` command run
against an FPGA-targeted synthesized netlist. Yosys (used for the synthesis report above)
performs technology-independent logic synthesis and does not include a power estimator.

**What is proven in this project:**
- The RTL-level technique (operand isolation) is correctly implemented and functions as intended
- The reduction in switching activity is logically guaranteed when `enable = 0` (operand bits are constant, so the downstream combinational cloud cannot toggle)

**What would require Vivado (or similar) to additionally prove:**
- Actual estimated mW power figures
- A side-by-side power comparison for `enable = 1` vs `enable = 0` on real FPGA fabric

This distinction — and how to extend the project with Vivado power reports — is discussed
further in `docs/project_report.md`.

---

## 📸 Screenshots / Proof Checklist

- [x] RTL code
- [x] Testbench code
- [x] Simulation console log (PASS/FAIL)
- [x] Full waveform view
- [x] Zoomed waveform — ADD operation with flags
- [x] Zoomed waveform — `enable = 0` forcing output to 0
- [x] Yosys synthesis report (gate-level utilization)
- [ ] Vivado FPGA-specific utilization report (optional)
- [ ] Vivado power report (optional)
- [ ] FPGA LED output (only if hardware available)

---

## 🚀 Future Improvements

- Run FPGA-targeted synthesis in Xilinx Vivado for power and LUT/FF utilization reports
- Add a clock-gated pipelined version of the ALU
- Gate-level power analysis using SAIF-based switching activity from simulation
- Extend to a 16-bit ALU with multiplier/divider support
- Add formal verification or coverage-driven testbench

---

## 🎓 Learning Outcomes

- RTL design of an opcode-driven combinational ALU
- Self-checking testbench methodology in Verilog
- Low-power RTL technique: operand isolation
- FPGA synthesis flow and interpreting utilization/power reports
- End-to-end VLSI project workflow: design → verify → synthesize → document

---

## 👤 Author

**Rakshitha A S**
B.E. Cybersecurity, ACS College of Engineering, Bengaluru (VTU)
GitHub: [Rakshitha262004](https://github.com/Rakshitha262004)