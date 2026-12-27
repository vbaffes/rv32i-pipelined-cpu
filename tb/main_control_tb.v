module main_control_tb;
    reg  [6:0] opcode;
    wire       RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch;
    wire [1:0] ALUOp;
    integer    errors = 0;

    main_control dut (.opcode(opcode),
                      .RegWrite(RegWrite), .ALUSrc(ALUSrc),
                      .MemRead(MemRead), .MemWrite(MemWrite),
                      .MemToReg(MemToReg), .Branch(Branch), .ALUOp(ALUOp));

    task check(input eRegWrite, input eALUSrc, input eMemRead, input eMemWrite,
               input eMemToReg, input eBranch, input [1:0] eALUOp,
               input [8*20:1] name);
    begin
        #10;
        if (RegWrite !== eRegWrite || ALUSrc !== eALUSrc || MemRead !== eMemRead ||
            MemWrite !== eMemWrite || MemToReg !== eMemToReg || Branch !== eBranch ||
            ALUOp !== eALUOp) begin
            $display("FAIL: %0s  got %b%b%b%b%b%b%b, expected %b%b%b%b%b%b%b",
                     name, RegWrite, ALUSrc, MemRead, MemWrite, MemToReg, Branch, ALUOp,
                     eRegWrite, eALUSrc, eMemRead, eMemWrite, eMemToReg, eBranch, eALUOp);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        opcode = 7'b0110011; // add (R-type)
        check(1,0,0,0,0,0, 2'b10, "add");

        opcode = 7'b0000011; // lw
        check(1,1,1,0,1,0, 2'b00, "lw");

        opcode = 7'b0010011; // addi
        check(1,1,0,0,0,0, 2'b00, "addi");

        opcode = 7'b0100011; // sw
        check(0,1,0,1,0,0, 2'b00, "sw");

        opcode = 7'b1100011; // beq
        check(0,0,0,0,0,1, 2'b01, "beq");

        opcode = 7'b1111111; // unused opcode
        check(0,0,0,0,0,0, 2'b00, "default");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule