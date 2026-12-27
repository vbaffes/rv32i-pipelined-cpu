# 5-Stage Pipelined RISC-V (RV32I) Processor

A 32-bit RISC-V (`RV32I`) pipelined processor implemented in Verilog HDL, featuring full data forwarding, load-use hazard stalling, register file bypassing, and control hazard flushing.

![CPU Architecture Diagram](cpu_final.drawio.png.png)

## Features
* **Full RV32I Base Integer Instruction Set:** Supports R-type, I-type, S-type, B-type, U-type (`lui`, `auipc`), and J-type (`jal`, `jalr`) instructions, including sub-word loads/stores (`lb`, `lbu`, `lh`, `lhu`, `lw`, `sb`, `sh`, `sw`) and all 6 branch conditions.
* **5-Stage Pipeline:** `IF` → `ID` → `EX` → `MEM` → `WB` with dedicated pipeline registers (`if_id_reg`, `id_ex_reg`, `ex_mem_reg`, `mem_wb_reg`).
* **Data Hazard Handling:**
  * `EX -> EX` and `MEM -> EX` forwarding unit (supporting ALU results, `lui`, `auipc`, `jal`, and `jalr`).
  * `WB -> ID` internal register file bypass with hardwired `x0 = 0`.
  * Load-use hazard detection unit inserting a 1-cycle stall and `nop` bubble.
* **Control Hazard Handling:** `EX`-stage branch and jump resolution with a 2-cycle pipeline flush (`IF/ID` and `ID/EX`).

## Repository Structure
* `rtl/` — Synthesizable Verilog modules for the processor datapath, control, and memories.
* `tb/` — Self-checking testbenches and machine code test programs.
* `docs/` — Architecture schematic (`.drawio` and `.png`) and detailed design notes (`DESIGN.md`).

## How to Run Simulation (Icarus Verilog)
From the root directory of the repository, compile and run the self-checking stress testbench:

```bash
iverilog -o sim.vvp rtl/*.v tb/tb_cpu_stress.v
vvp sim.vvp
```

To inspect waveforms in GTKWave:
```bash
gtkwave cpu_stress.vcd
```

## Documentation
See [DESIGN.md](docs/DESIGN.md) for detailed architectural explanations and module-level design decisions.
