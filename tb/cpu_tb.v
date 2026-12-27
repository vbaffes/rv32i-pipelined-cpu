module cpu_tb;
    reg clk = 0;
    reg reset;

    cpu dut (.clk(clk), .reset(reset));

    // clock: flips every 5 time units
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

    task check_mem(input [31:0] addr_word, input [31:0] expected, input [8*20:1] name);
    begin
        if (dut.dm.mem[addr_word] !== expected) begin
            $display("FAIL: %0s  got %h, expected %h", name, dut.dm.mem[addr_word], expected);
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

        // 12 instructions, give it generous margin: 30 cycles
        repeat (30) @(posedge clk);
        #1;

        check_reg(1, 32'd5,  "x1 = 5");
        check_reg(2, 32'd3,  "x2 = 3");
        check_reg(3, 32'd8,  "x3 = 8");
        check_reg(4, 32'd8,  "x4 = 8");
        //check_reg(5, 32'd0,  "x5 unwritten (branch skipped it)");
        check_reg(6, 32'd42, "x6 = 42");
        check_reg(7, 32'd2,  "x7 = 2");
        check_reg(8, 32'd1,  "x8 = 1");
        check_reg(9, 32'd7,  "x9 = 7");
        check_mem(0, 32'd8,  "mem[0] = 8");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

integer k;

initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, cpu_tb);

    for (k = 0; k < 32; k = k + 1)
        $dumpvars(0, dut.reg_file.regs[k]);

    for (k = 0; k < 64; k = k + 1)
        $dumpvars(0, dut.dm.mem[k]);
end
endmodule