# Capstone Project 1 — Pipelined Wallace Tree Multiplier

![Status](https://img.shields.io/badge/Simulation-PASSED-brightgreen)
![Language](https://img.shields.io/badge/Language-Verilog%20HDL-blue)
![Tests](https://img.shields.io/badge/Tests-66549%20Passed-brightgreen)
![Pipeline](https://img.shields.io/badge/Pipeline-3%20Stage-orange)

> **IITM Pravartak VLSI Capstone Program — Project 1**  
> Design and Implementation of a Pipelined Wallace Tree Multiplier using Verilog HDL

---

## 📌 Project Overview

This project implements an **8×8 Pipelined Wallace Tree Multiplier** in Verilog HDL.  
The design takes two 8-bit unsigned inputs `A[7:0]` and `B[7:0]` and produces a 16-bit product `P[15:0]` using a 3-stage pipeline architecture.

- **Throughput:** 1 result per clock cycle (after 3-cycle pipeline fill)
- **Latency:** 3 clock cycles
- **Clock:** 50 MHz
- **Reset:** Active Low Synchronous (`rst_n`)

---

## 📁 Directory Structure

```
Wallace_Multiplier/
│
├── rtl/
│   ├── wallace_tree_mult_8x8.v   ← Top-level pipelined multiplier
│   ├── full_adder.v              ← 1-bit Full Adder
│   ├── half_adder.v              ← 1-bit Half Adder
│   └── cla_adder_16.v            ← 16-bit Carry Lookahead Adder
│
├── tb/
│   └── tb_wallace_tree_mult_8x8.v  ← Self-checking testbench
│
├── sim/
│   └── waveform.vcd              ← GTKWave simulation dump
│
├── reports/
│   └── Capstone1_Report.docx     ← Project report
│
└── README.md
```

---

## 🏗️ Architecture

### Block Diagram

```
A[7:0] ──┐
          ├──► [ STAGE 1 ] ──D/Q──► [ STAGE 2 ] ──D/Q──► [ STAGE 3 ] ──D/Q──► P[15:0]
B[7:0] ──┘   Partial Prod.        Wallace Tree         CLA Adder             valid_out
              8×8 AND Array         Reduction            16-bit CLA
                   CLK                  CLK                   CLK
```

### Pipeline Stages

| Stage | Function | Description |
|-------|----------|-------------|
| Stage 1 | Partial Product Generation | 8×8 AND array generates 64 partial products; registered at clock edge |
| Stage 2 | Wallace Tree Reduction | CSA tree reduces 8 rows to 2 rows; registered at clock edge |
| Stage 3 | Final CLA Addition | 16-bit Carry Lookahead Adder produces final product; registered at clock edge |

### Module Hierarchy

```
wallace_tree_mult_8x8        ← Top-level
├── full_adder               ← 1-bit Full Adder
├── half_adder               ← 1-bit Half Adder
└── cla_adder_16             ← 16-bit CLA (4 × 4-bit groups)
```

---

## ⚙️ Design Specifications

| Parameter | Value |
|-----------|-------|
| Operand Width | 8-bit |
| Output Width | 16-bit |
| Architecture | Pipelined Wallace Tree |
| Pipeline Stages | 3 |
| Clock Frequency | 50 MHz |
| Reset | Active Low Synchronous |
| Language | Verilog HDL |
| Latency | 3 clock cycles |
| Throughput | 1 result/cycle |

---

## 🚀 How to Run Simulation

### Prerequisites
- [Icarus Verilog](http://bleyer.org/icarus) (Windows) or `sudo apt install iverilog` (Linux)
- [GTKWave](http://gtkwave.sourceforge.net) for waveform viewing

### Steps

**1. Navigate to sim folder**
```bash
cd Wallace_Multiplier/sim
```

**2. Compile**
```bash
iverilog -o sim_out ../rtl/full_adder.v ../rtl/half_adder.v ../rtl/cla_adder_16.v ../rtl/wallace_tree_mult_8x8.v ../tb/tb_wallace_tree_mult_8x8.v
```

**3. Run simulation**
```bash
vvp sim_out
```

**4. View waveform**
```bash
gtkwave waveform.vcd
```

---

## ✅ Simulation Results

```
============================================
  SIMULATION COMPLETE – PASS/FAIL SUMMARY
============================================
  Total Tests : 66549
  PASSED      : 66549
  FAILED      : 0
  RESULT      : *** ALL TESTS PASSED ***
============================================
```

### Test Coverage

| Test Block | Description | Count |
|------------|-------------|-------|
| Block 1 | Corner/boundary cases | 8 |
| Block 2 | Exhaustive — all 256×256 combinations | 65,536 |
| Block 3 | Pseudo-random cases | 1,000 |
| **Total** | | **66,544** |

---

## 📊 Simulation Waveform

The waveform below shows the 3-cycle pipeline latency — `valid_out` goes high and `P[15:0]` shows the correct product exactly 3 clock cycles after inputs are applied.

![Waveform](sim/waveform_screenshot.png)

---

## 📈 Performance

| Metric | Value |
|--------|-------|
| Latency | 3 clock cycles (60 ns @ 50 MHz) |
| Throughput | 50 million multiplications/second |
| Test Coverage | 100% (exhaustive 8×8) |
| Pass Rate | 66,549 / 66,549 (100%) |

---

## 📝 Deliverables

- [x] Verilog RTL Code (4 modules)
- [x] Self-checking Testbench
- [x] Simulation Waveform (VCD)
- [x] Project Report (DOCX)

---

## 👤 Author

- **Name:Debdeep Chatterjee
- **Register No:23202603
- **Course:VLSI Design & Verification — Capstone 1
- **Date:27 June 2026

---

