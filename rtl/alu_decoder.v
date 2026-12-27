module alu_decoder(
    input [1:0] ALUOp,
    input [2:0] func3,
    input func7_5, // bit 5 of func7 (instr[30])

    output reg [3:0] ALUcontrol
);

always @(*) begin
    case (ALUOp)
        2'b00: ALUcontrol = 4'b0000; // ADD
        2'b01: begin // B type
            case (func3)
                3'b000, 3'b001: ALUcontrol = 4'b0001; // SUB (beq, bne)                
                3'b100, 3'b101: ALUcontrol = 4'b1000; // SLT (blt, bge)
                3'b110, 3'b111: ALUcontrol = 4'b1001; // SLTU (bltu, bgeu)
                default: ALUcontrol = 4'b0000;
            endcase
        end
        2'b10: begin
            case (func3)
                3'b000: if (func7_5)                // instr[30] = 1
                            ALUcontrol = 4'b0001;    // SUB
                        else                        // instr[30] = 0
                            ALUcontrol = 4'b0000;    // ADD   
                3'b110: ALUcontrol = 4'b0011; // OR
                3'b111: ALUcontrol = 4'b0010; // AND
                3'b100: ALUcontrol = 4'b0100; // XOR
                3'b001: ALUcontrol = 4'b0101; // SLL
                3'b101: if (func7_5)
                            ALUcontrol = 4'b0111; // SRA
                        else
                            ALUcontrol = 4'b0110; // SRL
                3'b010: ALUcontrol = 4'b1000; // SLT
                3'b011: ALUcontrol = 4'b1001; // SLTU
                default: ALUcontrol = 4'b0000;
            endcase
        end
        2'b11: begin    // I type ektos apo loads
            case (func3)
                3'b000: ALUcontrol = 4'b0000; // ADD (addi)
                3'b010: ALUcontrol = 4'b1000; // SLT (slti)
                3'b011: ALUcontrol = 4'b1001; // SLTU (sltiu)
                3'b100: ALUcontrol = 4'b0100; // XOR (xori)
                3'b110: ALUcontrol = 4'b0011; // OR (ori)
                3'b111: ALUcontrol = 4'b0010; // AND (andi)
                3'b001: ALUcontrol = 4'b0101; // SLL (slli)
                3'b101: if (func7_5)
                            ALUcontrol = 4'b0111; // SRA (srai)
                        else
                            ALUcontrol = 4'b0110; // SRL (srli)
                default: ALUcontrol = 4'b0000;
            endcase
        end
        default: ALUcontrol = 4'b0000;
        endcase           
end
endmodule