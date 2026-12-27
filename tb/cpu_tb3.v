module cpu_tb3;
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
        $dumpvars(0, cpu_tb3);

        reset = 1;
        @(posedge clk); @(posedge clk);
        reset = 0;

        // 15 instructions, some skipped, generous margin
        repeat (40) @(posedge clk);
        #1;

        check_reg(1,  32'd5,  "x1 = 5");
        check_reg(2,  32'd10, "x2 = 10");
        check_reg(3,  32'd5,  "x3 = 5");
        check_reg(6,  32'd42, "x6 = 42 (bltu not taken)");
        check_reg(7,  32'd44, "x7 = 44 (jal link)");
        check_reg(9,  32'd52, "x9 = 52 (jalr link)");
        check_reg(10, 32'd48, "x10 = 48");
        check_reg(12, 32'd7,  "x12 = 7 (landed after jalr)");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule