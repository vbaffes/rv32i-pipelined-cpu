module branch_unit(
    input [2:0] func3,
    input zero, // zero flag from ALU
    input alu_0, // result[0] from ALU

    output reg branch_taken
);

always @(*) begin
    case (func3)
        3'b000: branch_taken = zero;   // beq
        3'b001: branch_taken = !zero;  // bne
        3'b100, 3'b110: branch_taken = alu_0;  // blt, bltu (signed handled by the ALU)
        3'b101, 3'b111: branch_taken = !alu_0; // bge, bgeu (signed handled by the ALU)
        default: branch_taken = 1'b0;
    endcase
end

endmodule