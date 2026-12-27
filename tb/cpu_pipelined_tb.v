module cpu_pipelined_tb;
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
        $dumpvars(0, cpu_pipelined_tb);

        reset = 1;
        @(posedge clk); @(posedge clk);
        reset = 0;

        // 9 instructions + 4-cycle pipeline fill, generous margin
        repeat (25) @(posedge clk);
        #1;

        check_reg(1, 32'd100, "x1 = 100");
        check_reg(2, 32'd1,   "x2 = 1");
        check_reg(3, 32'd2,   "x3 = 2");
        check_reg(4, 32'd3,   "x4 = 3");
        check_reg(5, 32'd4,   "x5 = 4");
        check_reg(6, 32'd100, "x6 = 100 (loaded back)");
        check_reg(7, 32'd55,  "x7 = 55");
        check_reg(8, 32'd66,  "x8 = 66");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule