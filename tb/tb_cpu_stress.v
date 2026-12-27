`timescale 1ns / 1ps

module tb_cpu_stress;

    reg clk;
    reg reset;

    cpu_pipelined dut (
        .clk(clk),
        .reset(reset)
    );

    // 100 MHz clock (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    integer i;
    integer errors = 0;

    task check_reg;
        input [4:0] reg_num;
        input [31:0] expected;
        input [8*36-1:0] test_name;
        begin
            if (dut.reg_file.regs[reg_num] !== expected) begin
                $display("[FAIL] %0s | x%0d = 0x%08h (expected 0x%08h)",
                         test_name, reg_num, dut.reg_file.regs[reg_num], expected);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | x%0d = 0x%08h",
                         test_name, reg_num, dut.reg_file.regs[reg_num]);
            end
        end
    endtask

    task check_mem;
        input [5:0] word_idx;
        input [31:0] expected;
        input [8*36-1:0] test_name;
        begin
            if (dut.dm.mem[word_idx] !== expected) begin
                $display("[FAIL] %0s | dm.mem[%0d] = 0x%08h (expected 0x%08h)",
                         test_name, word_idx, dut.dm.mem[word_idx], expected);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | dm.mem[%0d] = 0x%08h",
                         test_name, word_idx, dut.dm.mem[word_idx]);
            end
        end
    endtask

    initial begin
        $dumpfile("cpu_stress.vcd");
        $dumpvars(0, tb_cpu_stress);

        reset = 1;

        // Wait #1 so instruction_memory's $readmemh finishes before we overwrite mem[]
        #1;

        // Initialize registers & instruction memory to clean known states
        for (i = 0; i < 32; i = i + 1)
            dut.reg_file.regs[i] = 32'd0;

        for (i = 0; i < 64; i = i + 1)
            dut.instr_mem.mem[i] = 32'h00000013; // NOP (addi x0, x0, 0)

        // =====================================================================
        // 1. x0 HARDWIRE & FORWARDING IMMUNITY (Words 0..1)
        // =====================================================================
        dut.instr_mem.mem[0]  = 32'h07b00013; // 0x00: addi x0, x0, 123   (must stay 0)
        dut.instr_mem.mem[1]  = 32'h00a00093; // 0x04: addi x1, x0, 10    (x1 = 10, must not forward 123)

        // =====================================================================
        // 2. EX->EX & MEM->EX FORWARDING + SHIFTS / SIGNED COMPARE (Words 2..6)
        // =====================================================================
        dut.instr_mem.mem[2]  = 32'h01408113; // 0x08: addi x2, x1, 20    (EX->EX x1=10 -> x2 = 30)
        dut.instr_mem.mem[3]  = 32'h401101b3; // 0x0C: sub  x3, x2, x1    (EX->EX x2=30, MEM->EX x1=10 -> x3 = 20)
        dut.instr_mem.mem[4]  = 32'h00219213; // 0x10: slli x4, x3, 2     (20 << 2 = 80 -> x4 = 80)
        dut.instr_mem.mem[5]  = 32'hfe000293; // 0x14: addi x5, x0, -32   (x5 = 0xFFFFFFE0)
        dut.instr_mem.mem[6]  = 32'h4022d313; // 0x18: srai x6, x5, 2     (-32 >>> 2 = -8 -> x6 = 0xFFFFFFF8)

        // =====================================================================
        // 3. SUB-WORD STORES & LOADS: sb, sh, lb, lbu, lh, lhu + STALLS (Words 7..13)
        // =====================================================================
        dut.instr_mem.mem[7]  = 32'h08000393; // 0x1C: addi x7, x0, 0x80  (128 = -128 signed 8-bit)
        dut.instr_mem.mem[8]  = 32'h00700023; // 0x20: sb   x7, 0(x0)     (EX->EX ForwardB x7=0x80 -> dm[0][7:0] = 0x80)
        dut.instr_mem.mem[9]  = 32'h00000403; // 0x24: lb   x8, 0(x0)     (sign-extended -> x8 = 0xFFFFFF80)
        dut.instr_mem.mem[10] = 32'h00004483; // 0x28: lbu  x9, 0(x0)     (zero-extended -> x9 = 0x00000080)
        dut.instr_mem.mem[11] = 32'h00940533; // 0x2C: add  x10, x8, x9   (STALL 1 cycle on lbu! -128 + 128 = 0 -> x10 = 0)
        dut.instr_mem.mem[12] = 32'h00601123; // 0x30: sh   x6, 2(x0)     (dm[0][31:16] = 0xFFF8 -> dm[0] = 0xFFF80080)
        dut.instr_mem.mem[13] = 32'h00205583; // 0x34: lhu  x11, 2(x0)    (zero-extended -> x11 = 0x0000FFF8)

        // =====================================================================
        // 4. LOAD-USE STALL IMMEDIATELY FOLLOWED BY BRANCH + FLUSH (Words 14..18)
        // =====================================================================
        dut.instr_mem.mem[14] = 32'h00402223; // 0x38: sw   x4, 4(x0)     (dm[1] = 80)
        dut.instr_mem.mem[15] = 32'h00402603; // 0x3C: lw   x12, 4(x0)    (x12 = 80)
        dut.instr_mem.mem[16] = 32'h00460663; // 0x40: beq  x12, x4, +12  (STALL 1 cycle, then TAKEN -> 0x4C)
        dut.instr_mem.mem[17] = 32'h3e700693; // 0x44: addi x13, x0, 999  (WRONG PATH - must be flushed!)
        dut.instr_mem.mem[18] = 32'h37800713; // 0x48: addi x14, x0, 888  (WRONG PATH - must be flushed!)

        // =====================================================================
        // 5. UNSIGNED VS SIGNED BRANCHES (bltu & bge) + LOOP (Words 19..27)
        // =====================================================================
        // x6 = -8 (0xFFFFFFF8), x1 = 10 (0x0000000A)
        dut.instr_mem.mem[19] = 32'h00136463; // 0x4C: bltu x6, x1, +8    (NOT TAKEN: 0xFFFFFFF8 > 10 unsigned)
        dut.instr_mem.mem[20] = 32'h00100793; // 0x50: addi x15, x0, 1    (MUST EXECUTE -> x15 = 1)
        dut.instr_mem.mem[21] = 32'h0060d463; // 0x54: bge  x1, x6, +8    (TAKEN: 10 >= -8 signed -> 0x5C)
        dut.instr_mem.mem[22] = 32'h29a00793; // 0x58: addi x15, x0, 666  (WRONG PATH - must be flushed!)

        // Tight Loop: sum 1..5 = 15 (Words 23..28)
        dut.instr_mem.mem[23] = 32'h00000813; // 0x5C: addi x16, x0, 0    (sum = 0)
        dut.instr_mem.mem[24] = 32'h00100893; // 0x60: addi x17, x0, 1    (i = 1)
        dut.instr_mem.mem[25] = 32'h00600913; // 0x64: addi x18, x0, 6    (limit = 6)
        dut.instr_mem.mem[26] = 32'h01180833; // 0x68: add  x16, x16, x17 (sum += i)
        dut.instr_mem.mem[27] = 32'h00188893; // 0x6C: addi x17, x17, 1   (i++)
        dut.instr_mem.mem[28] = 32'hff289ce3; // 0x70: bne  x17, x18, -8  (if i != 6, branch back to 0x68)

        // =====================================================================
        // 6. JAL & JALR RETURN ADDRESS + FLUSH (Words 29..34)
        // =====================================================================
        dut.instr_mem.mem[29] = 32'h00c000ef; // 0x74: jal  x1, +12       (jump to 0x80, x1 = 0x78)
        dut.instr_mem.mem[30] = 32'h30900993; // 0x78: addi x19, x0, 777  (WRONG PATH - must be flushed!)
        dut.instr_mem.mem[31] = 32'h22b00a13; // 0x7C: addi x20, x0, 555  (WRONG PATH - must be flushed!)
        // Subroutine at 0x80 (Word 32):
        dut.instr_mem.mem[32] = 32'h00408a93; // 0x80: addi x21, x1, 4    (reads x1=0x78 -> x21 = 0x7C)
        dut.instr_mem.mem[33] = 32'h00808067; // 0x84: jalr x0, 8(x1)     (jump to 0x78 + 8 = 0x80? -> 0x88)
        dut.instr_mem.mem[34] = 32'h1bc00b13; // 0x88: addi x22, x0, 444  (0x78 + 8 = 0x80 would loop! Let's fix offset to +16 = 0x88)
        // Fix Word 33 offset to 0x78 + 16 (0x10) = 0x88:
        dut.instr_mem.mem[33] = 32'h01008067; // 0x84: jalr x0, 16(x1)    (jump to 0x78 + 16 = 0x88)

        // =====================================================================
        // 7. LUI, AUIPC & BACK-TO-BACK LUI FORWARDING CHECK (Words 35..39)
        // =====================================================================
        dut.instr_mem.mem[35] = 32'h12345b97; // 0x8C: auipc x23, 0x12345 (x23 = 0x0000008C + 0x12345000 = 0x1234508C)
        dut.instr_mem.mem[36] = 32'h00001c37; // 0x90: lui   x24, 1       (x24 = 0x00001000)
        dut.instr_mem.mem[37] = 32'h001c0c93; // 0x94: addi  x25, x24, 1  (EX->EX forward after lui! x25 = 0x00001001)

        // Done marker
        dut.instr_mem.mem[38] = 32'h00100f93; // 0x98: addi x31, x0, 1

        // =====================================================================
        // RELEASE RESET & RUN
        // =====================================================================
        #19; // Total 20 ns reset (2 clock edges)
        reset = 0;

        // Run 120 clock cycles (1200 ns)
        #1200;

        $display("\n================ RV32I PIPELINE STRESS TEST ================");
        check_reg(5'd0,  32'd0,          "T1: x0 hardwired zero");
        check_reg(5'd1,  32'h00000078,   "T1/T6: x1 (jal return addr)");
        check_reg(5'd2,  32'd30,         "T2: EX->EX forward (addi)");
        check_reg(5'd3,  32'd20,         "T2: EX->EX & MEM->EX (sub)");
        check_reg(5'd4,  32'd80,         "T2: Shift left (slli)");
        check_reg(5'd6,  32'hFFFFFFF8,   "T2: Arith shift right (srai)");
        check_reg(5'd8,  32'hFFFFFF80,   "T3: Sign-ext byte load (lb)");
        check_reg(5'd9,  32'h00000080,   "T3: Zero-ext byte load (lbu)");
        check_reg(5'd10, 32'd0,          "T3: Load-use stall + add");
        check_reg(5'd11, 32'h0000FFF8,   "T3: Zero-ext half load (lhu)");
        check_mem(6'd0,  32'hFFF80080,   "T3: Sub-word sb + sh in dmem[0]");
        check_reg(5'd12, 32'd80,         "T4: Load before beq");
        check_reg(5'd13, 32'd0,          "T4: Branch flush slot 1");
        check_reg(5'd14, 32'd0,          "T4: Branch flush slot 2");
        check_reg(5'd15, 32'd1,          "T5: bltu not-taken + bge taken");
        check_reg(5'd16, 32'd15,         "T5: Loop sum(1..5)");
        check_reg(5'd17, 32'd6,          "T5: Loop counter final");
        check_reg(5'd19, 32'd0,          "T6: JAL flush slot 1");
        check_reg(5'd20, 32'd0,          "T6: JAL flush slot 2");
        check_reg(5'd21, 32'h0000007C,   "T6: JAL ra read");
        check_reg(5'd22, 32'd444,        "T6: JALR jump target");
        check_reg(5'd23, 32'h1234508C,   "T7: AUIPC");
        check_reg(5'd24, 32'h00001000,   "T7: LUI");
        check_reg(5'd25, 32'h00001001,   "T7: EX->EX forward after LUI");
        check_reg(5'd31, 32'd1,          "Completion flag (x31)");
        $display("============================================================");
        if (errors == 0)
            $display("ALL 25 STRESS CHECKS PASSED! (0 errors)\n");
        else
            $display("STRESS TEST COMPLETED WITH %0d FAILURE(S).\n", errors);
        $finish;
    end
endmodule