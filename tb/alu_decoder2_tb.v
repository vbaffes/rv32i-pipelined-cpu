module alu_decoder_tb;
    reg  [1:0] ALUOp;
    reg  [2:0] func3;
    reg        func7_5;
    wire [3:0] ALUcontrol;
    integer    errors = 0;

    alu_decoder dut (.ALUOp(ALUOp), .func3(func3), .func7_5(func7_5),
                     .ALUcontrol(ALUcontrol));

    task check(input [3:0] expected, input [8*20:1] name);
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
        // ALUOp = 00: always add (lw, sw)
        ALUOp = 2'b00; func3 = 3'b000; func7_5 = 0;
        check(4'b0000, "ALUOp=00 add");

        // ALUOp = 01: branches, grouped by comparison type
        ALUOp = 2'b01;
        func3 = 3'b000; check(4'b0001, "B beq -> SUB");
        func3 = 3'b001; check(4'b0001, "B bne -> SUB");
        func3 = 3'b100; check(4'b1000, "B blt -> SLT");
        func3 = 3'b101; check(4'b1000, "B bge -> SLT");
        func3 = 3'b110; check(4'b1001, "B bltu -> SLTU");
        func3 = 3'b111; check(4'b1001, "B bgeu -> SLTU");
        func3 = 3'b010; check(4'b0000, "B unused func3 defaults to 0");

        // ALUOp = 10: R-type
        ALUOp = 2'b10;
        func3 = 3'b000; func7_5 = 0; check(4'b0000, "R add");
        func3 = 3'b000; func7_5 = 1; check(4'b0001, "R sub");
        func3 = 3'b111; func7_5 = 0; check(4'b0010, "R and");
        func3 = 3'b110; func7_5 = 0; check(4'b0011, "R or");
        func3 = 3'b100; func7_5 = 0; check(4'b0100, "R xor");
        func3 = 3'b001; func7_5 = 0; check(4'b0101, "R sll");
        func3 = 3'b101; func7_5 = 0; check(4'b0110, "R srl");
        func3 = 3'b101; func7_5 = 1; check(4'b0111, "R sra");
        func3 = 3'b010; func7_5 = 0; check(4'b1000, "R slt");
        func3 = 3'b011; func7_5 = 0; check(4'b1001, "R sltu");

        // ALUOp = 11: I-type arithmetic (addi + logic/shift immediates)
        ALUOp = 2'b11;
        func3 = 3'b000; func7_5 = 0; check(4'b0000, "I addi");
        func3 = 3'b111; func7_5 = 0; check(4'b0010, "I andi");
        func3 = 3'b110; func7_5 = 0; check(4'b0011, "I ori");
        func3 = 3'b100; func7_5 = 0; check(4'b0100, "I xori");
        func3 = 3'b001; func7_5 = 0; check(4'b0101, "I slli");
        func3 = 3'b101; func7_5 = 0; check(4'b0110, "I srli");
        func3 = 3'b101; func7_5 = 1; check(4'b0111, "I srai");
        func3 = 3'b010; func7_5 = 0; check(4'b1000, "I slti");
        func3 = 3'b011; func7_5 = 0; check(4'b1001, "I sltiu");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule