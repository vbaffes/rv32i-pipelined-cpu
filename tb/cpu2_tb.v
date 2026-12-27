module cpu_tb;
    reg clk = 0;
    reg reset;

    cpu dut (.clk(clk), .reset(reset));

    always #5 clk = ~clk;

    integer errors = 0;

    task check_reg(input [4:0] regnum, input [31:0] expected, input [8*20:1] name);
    begin
        if (dut.reg_file.regs[regnum] !== expected) begin
            $display("FAIL: %0s  got %h, expected %h", name, dut.reg_file.regs[regnum], expected);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, cpu_tb);

        reset = 1;
        @(posedge clk); @(posedge clk);
        reset = 0;

        // 15 instructions, generous margin
        repeat (40) @(posedge clk);
        #1;

        check_reg(1,  32'h0000000c, "x1 = 12");
        check_reg(2,  32'h00000005, "x2 = 5");
        check_reg(3,  32'hfffffff8, "x3 = -8");
        check_reg(4,  32'h00000009, "x4 = xor");
        check_reg(5,  32'h00000180, "x5 = sll");
        check_reg(6,  32'h00000000, "x6 = srl");
        check_reg(7,  32'hffffffff, "x7 = sra");
        check_reg(8,  32'h00000001, "x8 = slt (signed, true)");
        check_reg(9,  32'h00000000, "x9 = sltu (unsigned, false)");
        check_reg(10, 32'h00000009, "x10 = xori");
        check_reg(11, 32'h00000030, "x11 = slli");
        check_reg(12, 32'h00000003, "x12 = srli");
        check_reg(13, 32'hfffffffe, "x13 = srai");
        check_reg(14, 32'h00000001, "x14 = slti (signed, true)");
        check_reg(15, 32'h00000000, "x15 = sltiu (unsigned, false)");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule