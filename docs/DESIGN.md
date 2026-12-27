# RISC-V Pipelined CPU (RV32I) — Design Log

Single-author implementation in Verilog, simulated with Icarus Verilog / GTKWave, following Patterson & Hennessy, Computer Organization and Design: The Hardware/Software Interface, RISC-V Edition. Built in two phases: a single-cycle core covering full RV32I, then converted to a 5-stage pipeline with forwarding, hazard stalling, and control-flow flushing.

## 1. Single-cycle core

**Modules:** `program_counter`, `instruction_memory`, `register_file`, `immediate_generator`, `main_control`, `alu_decoder`, `alu`, `branch_unit`, `data_memory`, wired together in `cpu.v`.

- Two-level ALU control (`ALUOp` from `main_control` → `ALUcontrol` from `alu_decoder`) so the control unit doesn’t need to know every `funct3`/`funct7` combination; it only signals *which category* of decode applies (always-add, always-sub, R-type decode, I-type decode).
- `branch_unit` is a separate module from the ALU: it interprets the ALU’s `zero`/`result[0]` outputs per `func3` to decide `branch_taken` for all six branches (`beq`/`bne`/`blt`/`bge`/`bltu`/`bgeu`), rather than recomputing comparisons itself.
- `RegWriteSrc` (3 bits) selects the register file’s write-back source from five options: ALU result, memory load data, `pc+4` (`jal`/`jalr`), `pc+imm` (`auipc`), raw immediate (`lui`).
- Immediate generator folds the branch/jump “shift left 1” step directly into the bit layout (the LSB is wired to `1'b0` in the B/J-type cases), rather than using a separate shifter stage as the textbook diagram does.
- Full RV32I: all R/I-type arithmetic, logic and shifts (with correct signed/unsigned handling for `sra`/`slt` vs `srl`/`sltu` via `$signed()`), all loads/stores including byte and halfword (`lb`/`lh`/`lbu`/`lhu`/`sb`/`sh`), all six branches, `jal`/`jalr`, `lui`/`auipc`.
- Misaligned memory access is explicitly unsupported (not trapped, not stitched across words) — a deliberate scope decision, documented rather than silently wrong.

Every module has its own testbench; the core was also tested end-to-end with hand-assembled programs (immediates, opcodes and branch/jump offsets encoded and cross-checked by hand) exercising every instruction group.

Both the single-cycle and pipelined datapaths were hand-drawn (draw.io) before and alongside implementation, tracing every signal against the Verilog, and used to catch a couple of real wiring mistakes before they reached simulation.

## 2. Pipeline conversion

Five stages (IF/ID/EX/MEM/WB), four pipeline registers (`if_id_reg`, `id_ex_reg`, `ex_mem_reg`, `mem_wb_reg`). Each register only carries forward what a later stage still needs — e.g. the full instruction doesn’t survive past `ID` (only `func3`/`func7_5`/`rs1`/`rs2`/`rd` do), and `read_data2` doesn’t survive past `EX/MEM` (only needed for the store in `MEM`).

**Where branches/jumps resolve:** in `EX`, not `MEM` as the textbook’s first diagram shows. The decision only depends on `EX`-stage signals (ALU `zero`/`result[0]`, carried `pc`/`imm`/`rs1`), so resolving it there combinationally costs a 2-instruction misprediction penalty instead of the textbook’s 3. This is a deliberate, documented deviation — moving resolution to `ID` (1-cycle penalty) is a known further optimization, intentionally deferred (see §4).

**Hazards handled:**

- *Forwarding* (`forwarding_unit`): compares the `EX`-stage instruction’s `rs1`/`rs2` against `rd` in `EX/MEM` and `MEM/WB` (MEM checked first — more recent). Feeds the ALU’s `A`/`B` inputs, the `jalr` target adder, and the store’s `write_data` (store-data forwarding). A separate `forward_data` mux in `MEM` covers non-ALU write-back sources (`lui`/`auipc`/`jal`/`jalr`) so those values can be forwarded too.
- *Load-use stall* (`hazard_detection_unit`): a load’s result isn’t available until it reaches `WB` (it comes from `data_memory`, not the ALU), so forwarding alone can’t cover an immediately-following dependent instruction. Detected by `ex_MemRead` + `rd`/`rs1`/`rs2` match; freezes the PC and `IF/ID` for one cycle and forces a bubble into `ID/EX`.
- *Control-hazard flush*: `flush = (PCSrc != 2'b00)`. Any taken branch or jump zeroes `IF/ID` and `ID/EX` for one cycle (the two instructions fetched behind it before resolution). `EX/MEM`/`MEM/WB` are untouched — older, legitimately-fetched instructions already past `EX` finish normally.

## 3. Bugs found during integration (and why they’re worth remembering)

- **Register-file same-cycle read/write race.** The register file’s read is combinational (`assign`) and its write is clocked; when an instruction in `WB` writes a register that an instruction in `ID` reads *that same cycle*, the combinational read returns the stale array value (the write hasn’t landed yet). Fixed with a bypass: `read_data1/2` checks `RegWrite && rd==rs1/rs2` and forwards `write_data` directly instead of reading `regs[]`. A load-use stall test happened to create exactly this timing coincidence, which is what surfaced it.

## 4. Known limitations / deliberately deferred

- No branch predictor — always effectively “predict not-taken”, full 2-cycle flush penalty on every taken branch/jump.
- Branch/jump resolution stays in `EX` rather than being moved to `ID` (would cut the penalty to 1 cycle but requires reworking forwarding, since `ID` doesn’t have `EX/MEM`/`MEM/WB` forwarding available in the same way).
- No M-extension (mul/div), no CSRs, no exceptions/interrupts (`ecall`/`ebreak`), no misaligned-access handling.

## 5. Testing summary

Per-module testbenches for all 12 modules (including the 4 pipeline registers, `forwarding_unit`, `hazard_detection_unit`). Integration tests: a hazard-free straight-line program (validated basic 5-stage timing with zero dependencies), a load-use hazard program (validated the stall path specifically), and a multi-section stress test covering `x0`-hardwire/forwarding immunity, EX→EX and MEM→EX forwarding with shifts/signed compares, sub-word loads/stores with stalls, a load-use stall immediately followed by a branch (stall+flush interaction), signed vs unsigned branches in a loop, `jal`/`jalr` return-address correctness under flush, and back-to-back `lui` forwarding. All sections pass.
