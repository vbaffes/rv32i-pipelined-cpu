module main_control(
    input [6:0] opcode,

    output reg RegWrite,
    output reg ALUSrc,
    output reg MemRead,
    output reg MemWrite,
    output reg jal_flag,
    output reg jalr_flag,
    output reg [2:0] RegWriteSrc,
    output reg Branch,    
    output reg [1:0] ALUOp
);
// data to be written to rd (write_data)
// RegWriteSrc = 000 (ALU result)
// RegWriteSrc = 001 (memory source)
// RegWriteSrc = 010 (pc_plus4)
// RegWriteSrc = 011 (branch_target (for auipc))
// RegWriteSrc = 100 (imm(for lui))

always @(*) begin
    case (opcode)
        7'b0110011: begin  // (R-type)
            RegWrite = 1;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b000;
            Branch   = 0;
            ALUOp    = 2'b10;
        end

        7'b0000011: begin  //  loads (I-type)
            RegWrite = 1;
            ALUSrc   = 1;
            MemRead  = 1;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b001;
            Branch   = 0;
            ALUOp    = 2'b00;
        end

        7'b0010011: begin  // (I-type)
            RegWrite = 1;
            ALUSrc   = 1;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b000;
            Branch   = 0;
            ALUOp    = 2'b11;
        end

        7'b0100011: begin  // (S-type)
            RegWrite = 0;
            ALUSrc   = 1;
            MemRead  = 0;
            MemWrite = 1;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b000;
            Branch   = 0;
            ALUOp    = 2'b00;
        end

        7'b1100011: begin  // (B-type)
            RegWrite = 0;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b000;
            Branch   = 1;
            ALUOp    = 2'b01;
        end

        7'b1101111: begin  // jal
            RegWrite = 1;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 1;
            jalr_flag = 0;
            RegWriteSrc = 3'b010;
            Branch   = 0;
            ALUOp    = 2'b00;
        end

        7'b1100111: begin  //  jalr
            RegWrite = 1;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 1;
            RegWriteSrc = 3'b010;
            Branch   = 0;
            ALUOp    = 2'b00;
        end

        7'b0010111: begin  // auipc (U type)
            RegWrite = 1;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b011;
            Branch   = 0;
            ALUOp    = 2'b00;
        end

        7'b0110111: begin  //  lui (U type)
            RegWrite = 1;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b100;
            Branch   = 0;
            ALUOp    = 2'b00;
        end

        default: begin     // unknown opcode: do nothing
            RegWrite = 0;
            ALUSrc   = 0;
            MemRead  = 0;
            MemWrite = 0;
            jal_flag = 0;
            jalr_flag = 0;
            RegWriteSrc = 3'b000;
            Branch   = 0;
            ALUOp    = 2'b00;
        end
    endcase
end

endmodule