module cpu_pipelined_tb2;
    reg clk = 0;
    reg reset;

    cpu_pipelined dut (.clk(clk), .reset(reset));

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
        $dumpvars(0, cpu_pipelined_tb2);

        reset = 1;
        @(posedge clk); @(posedge clk);
        reset = 0;

        repeat (20) @(posedge clk);
        #1;

        check_reg(1, 32'd99,  "x1 = 99 (reloaded)");
        check_reg(2, 32'd5,   "x2 = 5");
        check_reg(3, 32'd104, "x3 = 104 (load-use hazard)");
        check_reg(4, 32'd1,   "x4 = 1");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule