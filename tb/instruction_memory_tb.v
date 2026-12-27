module instruction_memory_tb;
    reg  [31:0] addr;
    wire [31:0] instr;
    integer     errors = 0;

    instruction_memory dut (.addr(addr), .instr(instr));

    task check(input [31:0] a, input [31:0] expected, input [8*30:1] name);
    begin
        addr = a;
        #10;
        if (instr !== expected) begin
            $display("FAIL: %0s  got %h, expected %h", name, instr, expected);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        check(32'd0, 32'h00500093, "addr 0: first instruction");
        check(32'd4, 32'h00600113, "addr 4: second instruction");
        check(32'd8, 32'h002081B3, "addr 8: third instruction");
        check(32'd12, 32'hxxxxxxxx, "addr 12: empty slot is x");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule