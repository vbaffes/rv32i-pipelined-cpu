module branch_unit_tb;
    reg  [2:0] func3;
    reg        zero;
    reg        alu_0;
    wire       branch_taken;
    integer    errors = 0;

    branch_unit dut (.func3(func3), .zero(zero), .alu_0(alu_0), .branch_taken(branch_taken));

    task check(input expected, input [8*20:1] name);
    begin
        #10;
        if (branch_taken !== expected) begin
            $display("FAIL: %0s  got %b, expected %b", name, branch_taken, expected);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        // beq: taken when zero=1
        func3 = 3'b000; zero = 1; alu_0 = 0; check(1'b1, "beq taken (zero=1)");
        func3 = 3'b000; zero = 0; alu_0 = 0; check(1'b0, "beq not taken (zero=0)");

        // bne: taken when zero=0
        func3 = 3'b001; zero = 0; alu_0 = 0; check(1'b1, "bne taken (zero=0)");
        func3 = 3'b001; zero = 1; alu_0 = 0; check(1'b0, "bne not taken (zero=1)");

        // blt: taken when alu_0=1
        func3 = 3'b100; zero = 0; alu_0 = 1; check(1'b1, "blt taken");
        func3 = 3'b100; zero = 0; alu_0 = 0; check(1'b0, "blt not taken");

        // bge: taken when alu_0=0
        func3 = 3'b101; zero = 0; alu_0 = 0; check(1'b1, "bge taken");
        func3 = 3'b101; zero = 0; alu_0 = 1; check(1'b0, "bge not taken");

        // bltu: taken when alu_0=1
        func3 = 3'b110; zero = 0; alu_0 = 1; check(1'b1, "bltu taken");
        func3 = 3'b110; zero = 0; alu_0 = 0; check(1'b0, "bltu not taken");

        // bgeu: taken when alu_0=0
        func3 = 3'b111; zero = 0; alu_0 = 0; check(1'b1, "bgeu taken");
        func3 = 3'b111; zero = 0; alu_0 = 1; check(1'b0, "bgeu not taken");

        // unused func3
        func3 = 3'b010; zero = 1; alu_0 = 1; check(1'b0, "unused func3 defaults to 0");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule