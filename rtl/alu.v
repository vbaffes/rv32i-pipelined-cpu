module alu(
    input [31:0] A,
    input [31:0] B,
    input [3:0] ALUcontrol,

    output reg [31:0] result,
    output zero
);

assign zero = (result == 0); //zero flag true if result=0

always @(*) begin
    case (ALUcontrol)
        4'b0000: result = A + B;                                    //ADD (add, addi, lw, sw)
        4'b0001: result = A - B;                                    //SUB (sub, beq, bne)
        4'b0010: result = A & B;                                    //AND (and, andi)
        4'b0011: result = A | B;                                    //OR (or, ori)
        4'b0100: result = A ^ B;                                    //XOR (xor, xori)
        4'b0101: result = A << B[4:0];                              //SLL (sll, slli)
        4'b0110: result = A >> B[4:0];                              //SRL (srl, srli)
        4'b0111: result = $signed(A) >>> B[4:0];                    //SRA (sra, srai)
        4'b1000: result = $signed(A) < $signed(B) ? 32'd1 : 32'd0;  //SLT (slt, slti, blt, bge)
        4'b1001: result = A < B ? 32'd1 : 32'd0;                    //SLTU (sltu, sltiu, bltu, bgeu)
        default: result = 32'b0;
    endcase
end
endmodule