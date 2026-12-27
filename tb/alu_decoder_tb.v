module alu_decoder_tb;
    reg  [1:0] ALUOp;
    reg  [2:0] func3;
    reg        func7_5;
    wire [2:0] ALUcontrol;
    integer    errors = 0;

    alu_decoder dut (.ALUOp(ALUOp), .func3(func3), .func7_5(func7_5),
                     .ALUcontrol(ALUcontrol));

    task check(input [2:0] expected, input [8*20:1] name);
    begin
        #10;
        if (ALUcontrol !== expected) begin
            $display("FAIL: %0s  got %b, expected %b", name, ALUcontrol, expected);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        // ALUOp = 00: always add, func3/func7_5 ignored
        ALUOp = 2'b00; func3 = 3'b000; func7_5 = 0;
        check(3'b000, "ALUOp=00 add");

        // ALUOp = 01: always sub
        ALUOp = 2'b01; func3 = 3'b000; func7_5 = 0;
        check(3'b001, "ALUOp=01 sub");

        // ALUOp = 10: R-type, decode by func3/func7_5
        ALUOp = 2'b10; func3 = 3'b000; func7_5 = 0;
        check(3'b000, "R-type add");

        ALUOp = 2'b10; func3 = 3'b000; func7_5 = 1;
        check(3'b001, "R-type sub");

        ALUOp = 2'b10; func3 = 3'b111;
        check(3'b010, "R-type and");

        ALUOp = 2'b10; func3 = 3'b110;
        check(3'b011, "R-type or");

        // unused combination
        ALUOp = 2'b10; func3 = 3'b001;
        check(3'b000, "unused func3 defaults to 0");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule