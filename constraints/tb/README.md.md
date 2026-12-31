# 8b/10b Line Encoder — Verilog RTL & FPGA Implementation

A synthesizable, modular **8b/10b line encoder** implemented in Verilog RTL with full Running Disparity (RD) tracking and control-character (`K28.5`) support. The design is functionally verified using self-checking testbenches in **AMD Vivado XSim** and synthesized, placed, routed, and timing-closed on a Xilinx Artix-7 FPGA using **AMD Vivado 2025.2**.

---

## Key Highlights
* **Modular RTL Architecture:** Clean separation into 5b/6b, 3b/4b, and `K28.5` sub-modules integrated under a top-level wrapper (`encoder_8b10b`).
* **DC Balance & Disparity Tracking:** Tracks incoming Running Disparity (`rd_in`), intermediate disparity between sub-blocks, and outputs updated Running Disparity (`rd_out`) to maintain DC balance.
* **Control Symbol Support:** Supports `K28.5` comma generation and flags unsupported control inputs via an `invalid_k` status signal.
* **Self-Checking Verification:** Verified with **100 / 100 passing test cases (`fail_count = 0`)** against independent reference models.
* **Timing Closure Met:** Achieved **WNS = +0.997 ns** and **WHS = +4.305 ns** with **0 failing endpoints** on Artix-7 (`xc7a12ticsg325-1L`).

---

## Architecture & Module Hierarchy

The top-level module **`encoder_8b10b`** splits the 8-bit input byte (`data_in[7:0]`) into two standard encoding stages alongside dedicated control-character handling:

1. **5b/6b Sub-Encoder (`rtl/encoder_5b6b.v`)**
   * Encodes the lower 5 bits (`data_in[4:0]`) into a 6-bit symbol based on `rd_in`.
   * Computes the intermediate running disparity fed into the 3b/4b stage.
2. **3b/4b Sub-Encoder (`rtl/encoder_3b4b.v`)**
   * Encodes the upper 3 bits (`data_in[7:5]`) into a 4-bit symbol using the intermediate disparity.
   * Produces the final updated running disparity (`rd_out`).
3. **K-Character Handler (`rtl/encoder_k28_5.v`)**
   * Handles special control symbol (`is_k = 1`) encoding for `K28.5`.
   * Asserts `invalid_k` when an unsupported K-code is requested.
4. **Top-Level Wrapper (`rtl/encoder_8b10b.v`)**
   * Integrates all three sub-blocks and drives the final 10-bit encoded output (`code_out[9:0]`), `rd_out`, and `invalid_k`.

---

## Top-Level Interface

| Signal | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `data_in` | Input | 8-bit (`[7:0]`) | Parallel 8-bit data or control byte to be encoded |
| `is_k` | Input | 1-bit | Control flag (`0`: Data character, `1`: Control `K`-character) |
| `rd_in` | Input | 1-bit | Incoming Running Disparity (`0`: RD-, `1`: RD+) |
| `code_out` | Output | 10-bit (`[9:0]`) | Encoded 10-bit line code symbol |
| `rd_out` | Output | 1-bit | Updated Running Disparity after encoding |
| `invalid_k` | Output | 1-bit | Error flag asserted for unsupported `K`-character inputs |

---

## Verification Results

Verification was performed in **AMD Vivado 2025.2 (XSim)** using both unit-level testbenches for each sub-module and a self-checking top-level testbench (`tb/tb_encoder_8b10b.v`) that compares DUT outputs against independent `encoder_5b6b` and `encoder_3b4b` reference instances.

* **Simulation Runtime:** `1,000 ns` (`1 µs`)
* **Total Tests Passed (`pass_count`):** `100` (`0x00000064`)
* **Total Tests Failed (`fail_count`):** `0` (`0x00000000`)

![Behavioral Simulation Waveform](docs/waveform.png)

---

## FPGA Implementation & Timing Summary

* **EDA Tool:** AMD Vivado 2025.2
* **Target Device:** Xilinx Artix-7 (`xc7a12ticsg325-1L`)
* **Timing Constraints:** `constraints/encoder_timing.xdc` (virtual clock constrained to `12.000 ns` period)

### Resource Utilization
| Resource | Used | Available | Utilization |
| :--- | :---: | :---: | :---: |
| **Slice LUTs** | 45 | 8,000 | 1% |
| **LUT as Logic** | 45 | 8,000 | 1% |
| **F7 Muxes** | 9 | 7,300 | <1% |
| **Slices** | 14 | 3,650 | 1% |
| **Bonded IOB** | 22 | 150 | 15% |

![Utilization Report](docs/utilization.png)

### Static Timing Analysis (Post-Implementation)
| Timing Metric | Value | Status |
| :--- | :---: | :--- |
| **Worst Negative Slack (WNS)** | `+0.997 ns` | Met |
| **Total Negative Slack (TNS)** | `0.000 ns` | Met |
| **Worst Hold Slack (WHS)** | `+4.305 ns` | Met |
| **Total Hold Slack (THS)** | `0.000 ns` | Met |
| **Failing Endpoints** | `0 / 12` | Clean |

> *"All user specified timing constraints are met."*

![Timing Summary](docs/timing_summary.png)

---

## Repository Structure

```text
8b10b-encoder-verilog/
├── rtl/
│   ├── encoder_8b10b.v        # Top-level 8b/10b encoder wrapper
│   ├── encoder_5b6b.v         # 5b/6b sub-encoder with RD tracking
│   ├── encoder_3b4b.v         # 3b/4b sub-encoder with RD tracking
│   └── encoder_k28_5.v        # K28.5 control symbol handler
├── tb/
│   ├── tb_encoder_8b10b.v     # Self-checking top-level testbench
│   ├── tb_encoder_5b6b.v      # Unit testbench for 5b/6b encoder
│   ├── tb_encoder_3b4b.v      # Unit testbench for 3b/4b encoder
│   └── tb_encoder_k28_5.v     # Unit testbench for K28.5 module
├── constraints/
│   └── encoder_timing.xdc     # Vivado timing constraints
├── docs/
│   ├── waveform.png           # XSim behavioral simulation waveform
│   ├── utilization.png        # Post-implementation utilization report
│   └── timing_summary.png     # Post-implementation timing summary
└── README.md

## How to Reproduce (AMD Vivado)
1. Create a new RTL project in **AMD Vivado 2025.2** targeting `xc7a12ticsg325-1L`.
2. Add all files from `rtl/` as **Design Sources**, `tb/` as **Simulation Sources**, and `constraints/encoder_timing.xdc` as **Constraints**.
3. Set `encoder_8b10b` as the top module for Synthesis/Implementation and `tb_encoder_8b10b` as the simulation top.
4. Run **Behavioral Simulation** to verify `pass_count = 100` and `fail_count = 0`.
5. Run **Synthesis → Implementation → Report Timing Summary / Report Utilization** to reproduce the hardware metrics above.

 ## Author
**Nishitha Chowdary Kavuri**  
B.Tech in Electronics and Communication Engineering (3rd Year)  
Sri Padmavathi Mahila Visvavidyalayam (SPMVV), Tirupati  
[Email]: nishithachowdarykavuri@gmail.com
