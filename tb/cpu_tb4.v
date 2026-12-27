module cpu_tb4;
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
        $dumpvars(0, cpu_tb4);

        reset = 1;
        @(posedge clk); @(posedge clk);
        reset = 0;

        repeat (10) @(posedge clk);
        #1;

        check_reg(1, 32'h12345000, "x1 = lui 0x12345");
        check_reg(2, 32'h00001004, "x2 = auipc pc+0x1000");
        check_reg(3, 32'h00000008, "x3 = auipc pc+0");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule