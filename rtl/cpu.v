module cpu(
    input clk,
    input reset
);

wire [31:0] pc, pc_next, pc_plus4, branch_target, jalr_target, instr; // branch_target is branch or jal target
wire [31:0] read_data1, read_data2, imm, alu_b, alu_result;
wire [31:0] read_data_mem, write_back_data;
wire [3:0] ALUcontrol;
wire [2:0] RegWriteSrc;
wire [1:0] ALUOp, PCSrc;
wire RegWrite, ALUSrc, MemRead, MemWrite, jal_flag, jalr_flag, Branch, zero, branch_taken;

program_counter pc1 (.clk(clk), .reset(reset), .pc_next(pc_next), .pc(pc));

instruction_memory instr_mem (.addr(pc), .instr(instr));

immediate_generator imm_gen (.instr(instr), .imm(imm));

register_file reg_file (.clk(clk), .rs1(instr[19:15]), .rs2(instr[24:20]), .rd(instr[11:7]), 
    .write_data(write_back_data), .RegWrite(RegWrite), .read_data1(read_data1), .read_data2(read_data2));

alu alu1 (.A(read_data1), .B(alu_b), .ALUcontrol(ALUcontrol), .result(alu_result), .zero(zero));

alu_decoder alu_d (.ALUOp(ALUOp), .func3(instr[14:12]), .func7_5(instr[30]), .ALUcontrol(ALUcontrol));

main_control mc (.opcode(instr[6:0]), .RegWrite(RegWrite), .ALUSrc(ALUSrc), .MemRead(MemRead), .MemWrite(MemWrite), 
    .jal_flag(jal_flag), .jalr_flag(jalr_flag), .RegWriteSrc(RegWriteSrc), .Branch(Branch), .ALUOp(ALUOp));

branch_unit bu (.func3(instr[14:12]), .zero(zero), .alu_0(alu_result[0]), .branch_taken(branch_taken));

data_memory dm (.clk(clk), .func3(instr[14:12]), .addr(alu_result), .write_data(read_data2), 
    .MemWrite(MemWrite), .MemRead(MemRead), .read_data(read_data_mem));  


assign pc_plus4 = pc + 32'd4; 
assign branch_target = pc + imm;
assign alu_b = ALUSrc ? imm : read_data2;
assign write_back_data = (RegWriteSrc == 3'b000) ? alu_result : 
    ((RegWriteSrc == 3'b001) ? read_data_mem : 
    ((RegWriteSrc == 3'b010) ? pc_plus4 : 
    ((RegWriteSrc == 3'b011) ? branch_target : 
    ((RegWriteSrc == 3'b100) ? imm : 32'd0))));

assign PCSrc[0] = (Branch & branch_taken) | jal_flag;
assign PCSrc[1] = jalr_flag;
assign jalr_target = read_data1 + imm;

assign pc_next = (PCSrc == 2'b00) ? pc_plus4 : 
    ((PCSrc == 2'b01) ? branch_target : 
    ((PCSrc == 2'b10) ? jalr_target : 32'd0));

endmodule

// PCSrc = 00 (pc_plus4), normal execution
// PCSrc = 01 (branch_target), branch or jal target
// PCSrc = 10 (jalr_target), jalr target

// data to be written to rd (write_data)
// RegWriteSrc = 000 (ALU result)
// RegWriteSrc = 001 (memory source)
// RegWriteSrc = 010 (pc_plus4)
// RegWriteSrc = 011 (branch_target (for auipc))
// RegWriteSrc = 100 (imm(for lui))