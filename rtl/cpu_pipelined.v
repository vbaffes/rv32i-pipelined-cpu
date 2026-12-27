module cpu_pipelined(
    input clk,
    input reset
);

// internal cpu wires
wire [31:0] pc, pc_next, pc_plus4, branch_target, jalr_target, jalr_clear, instr; // branch_target is branch or jal target
wire [31:0] read_data1, read_data2, imm, alu_b, alu_result, ForwardedA, ForwardedB, forward_data;
wire [31:0] read_data_mem, write_back_data;
wire [3:0] ALUcontrol;
wire [2:0] RegWriteSrc;
wire [1:0] ALUOp, PCSrc, ForwardA, ForwardB;
wire RegWrite, ALUSrc, MemRead, MemWrite, jal_flag, jalr_flag, Branch, zero, branch_taken, stall, flush;

// pipeline wires

// IF/ID reg output (ID/EX input) wires
wire [31:0] id_pc, id_instr, id_pc_plus4; 

// ID/EX reg output (EX/MEM input) wires
wire [31:0] ex_pc, ex_pc_plus4, ex_read_data1, ex_read_data2, ex_imm;
wire [4:0] ex_rs1, ex_rs2, ex_rd;
wire [2:0] ex_func3, ex_RegWriteSrc;
wire [1:0] ex_ALUOp;
wire ex_func7_5, ex_RegWrite, ex_ALUSrc, ex_MemRead, ex_MemWrite, ex_jal_flag, ex_jalr_flag, ex_Branch;

// EX/MEM reg output (MEM/WB input) wires
wire [31:0] mem_pc_plus4, mem_read_data2, mem_imm, mem_branch_target, mem_alu_result;
wire [4:0] mem_rd;
wire [2:0] mem_func3, mem_RegWriteSrc;
wire mem_RegWrite, mem_MemRead, mem_MemWrite;

// MEM/WB reg output wires
wire [31:0] wb_pc_plus4, wb_read_data_mem, wb_imm, wb_branch_target, wb_alu_result;
wire [4:0] wb_rd;
wire [2:0] wb_RegWriteSrc;
wire wb_RegWrite;



// IF stage
program_counter pc1 (.clk(clk), .reset(reset), .stall(stall), .pc_next(pc_next), .pc(pc));

instruction_memory instr_mem (.addr(pc), .instr(instr));

// IF/ID reg
if_id_reg if_id (.clk(clk), .reset(reset), .stall(stall), .flush(flush), .if_pc(pc), .if_instr(instr), .if_pc_plus4(pc_plus4), 
    .id_pc(id_pc), .id_instr(id_instr), .id_pc_plus4(id_pc_plus4));

// ID stage
immediate_generator imm_gen (.instr(id_instr), .imm(imm));

register_file reg_file (.clk(clk), .rs1(id_instr[19:15]), .rs2(id_instr[24:20]), .rd(wb_rd), 
    .write_data(write_back_data), .RegWrite(wb_RegWrite), .read_data1(read_data1), .read_data2(read_data2));

main_control mc (.opcode(id_instr[6:0]), .RegWrite(RegWrite), .ALUSrc(ALUSrc), .MemRead(MemRead), .MemWrite(MemWrite), 
    .jal_flag(jal_flag), .jalr_flag(jalr_flag), .RegWriteSrc(RegWriteSrc), .Branch(Branch), .ALUOp(ALUOp));

hazard_detection_unit hdu (.ex_MemRead(ex_MemRead), .ex_rd(ex_rd), 
    .id_rs1(id_instr[19:15]), .id_rs2(id_instr[24:20]), .stall(stall));

// ID/EX reg
id_ex_reg id_ex (
    //inputs
    .clk(clk), .reset(reset), .stall(stall), .flush(flush), .id_func3(id_instr[14:12]), .id_func7_5(id_instr[30]), 
    .id_pc(id_pc), .id_pc_plus4(id_pc_plus4), .id_rs1(id_instr[19:15]), .id_rs2(id_instr[24:20]), .id_rd(id_instr[11:7]), 
    .id_read_data1(read_data1), .id_read_data2(read_data2), .id_imm(imm), .id_RegWrite(RegWrite), .id_ALUSrc(ALUSrc), 
    .id_MemRead(MemRead), .id_MemWrite(MemWrite), .id_jal_flag(jal_flag), .id_jalr_flag(jalr_flag), 
    .id_RegWriteSrc(RegWriteSrc), .id_Branch(Branch), .id_ALUOp(ALUOp), 
    //outputs
    .ex_func3(ex_func3), .ex_func7_5(ex_func7_5), .ex_pc(ex_pc), .ex_pc_plus4(ex_pc_plus4), 
    .ex_rs1(ex_rs1), .ex_rs2(ex_rs2), .ex_rd(ex_rd), 
    .ex_read_data1(ex_read_data1), .ex_read_data2(ex_read_data2), .ex_imm(ex_imm), .ex_RegWrite(ex_RegWrite), 
    .ex_ALUSrc(ex_ALUSrc), .ex_MemRead(ex_MemRead), .ex_MemWrite(ex_MemWrite), .ex_jal_flag(ex_jal_flag), 
    .ex_jalr_flag(ex_jalr_flag), .ex_RegWriteSrc(ex_RegWriteSrc), .ex_Branch(ex_Branch), .ex_ALUOp(ex_ALUOp)
);

// EX stage

alu alu1 (.A(ForwardedA), .B(alu_b), .ALUcontrol(ALUcontrol), .result(alu_result), .zero(zero));

alu_decoder alu_d (.ALUOp(ex_ALUOp), .func3(ex_func3), .func7_5(ex_func7_5), .ALUcontrol(ALUcontrol));

branch_unit bu (.func3(ex_func3), .zero(zero), .alu_0(alu_result[0]), .branch_taken(branch_taken));

forwarding_unit fu (.ex_rs1(ex_rs1), .ex_rs2(ex_rs2), .mem_rd(mem_rd), .mem_RegWrite(mem_RegWrite), .wb_rd(wb_rd), 
    .wb_RegWrite(wb_RegWrite), .ForwardA(ForwardA), .ForwardB(ForwardB));

// EX/MEM reg
ex_mem_reg ex_mem (
    //inputs
    .clk(clk), .reset(reset), .ex_func3(ex_func3), .ex_RegWrite(ex_RegWrite), .ex_MemRead(ex_MemRead), 
    .ex_MemWrite(ex_MemWrite), .ex_RegWriteSrc(ex_RegWriteSrc), .ex_rd(ex_rd), .ex_alu_result(alu_result), 
    .ex_read_data2(ForwardedB), .ex_pc_plus4(ex_pc_plus4), .ex_imm(ex_imm), .ex_branch_target(branch_target),
    //outputs
    .mem_func3(mem_func3), .mem_RegWrite(mem_RegWrite), .mem_MemRead(mem_MemRead), .mem_MemWrite(mem_MemWrite), 
    .mem_RegWriteSrc(mem_RegWriteSrc), .mem_rd(mem_rd), .mem_alu_result(mem_alu_result), .mem_read_data2(mem_read_data2),
    .mem_pc_plus4(mem_pc_plus4), .mem_branch_target(mem_branch_target), .mem_imm(mem_imm)
);

// MEM stage
data_memory dm (.clk(clk), .func3(mem_func3), .addr(mem_alu_result), .write_data(mem_read_data2), 
    .MemWrite(mem_MemWrite), .MemRead(mem_MemRead), .read_data(read_data_mem));  

// MEM/WB reg
mem_wb_reg mem_wb (
    //inputs
    .clk(clk), .reset(reset), .mem_RegWrite(mem_RegWrite), .mem_RegWriteSrc(mem_RegWriteSrc), 
    .mem_rd(mem_rd), .mem_alu_result(mem_alu_result), .mem_read_data_mem(read_data_mem), 
    .mem_pc_plus4(mem_pc_plus4), .mem_branch_target(mem_branch_target), .mem_imm(mem_imm),
    //outputs
    .wb_RegWrite(wb_RegWrite), .wb_RegWriteSrc(wb_RegWriteSrc), 
    .wb_rd(wb_rd), .wb_alu_result(wb_alu_result), .wb_read_data_mem(wb_read_data_mem), 
    .wb_pc_plus4(wb_pc_plus4), .wb_branch_target(wb_branch_target), .wb_imm(wb_imm)
    );

// WB stage

// write data to register source mux
assign write_back_data = (wb_RegWriteSrc == 3'b000) ? wb_alu_result : 
    ((wb_RegWriteSrc == 3'b001) ? wb_read_data_mem : 
    ((wb_RegWriteSrc == 3'b010) ? wb_pc_plus4 : 
    ((wb_RegWriteSrc == 3'b011) ? wb_branch_target : 
    ((wb_RegWriteSrc == 3'b100) ? wb_imm : 32'd0))));

// branch/jump adders
assign branch_target = ex_pc + ex_imm;
assign PCSrc[0] = (ex_Branch & branch_taken) | ex_jal_flag;
assign PCSrc[1] = ex_jalr_flag;

// flush IF/ID and ID/EX if branch/jump is taken
assign flush = (PCSrc != 2'b00);

// forwarding muxes
assign ForwardedA = (ForwardA == 2'b00) ? ex_read_data1 : 
    ((ForwardA == 2'b10) ? forward_data : 
    ((ForwardA == 2'b01) ? write_back_data : 32'd0));

assign ForwardedB = (ForwardB == 2'b00) ? ex_read_data2 : 
    ((ForwardB == 2'b10) ? forward_data : 
    ((ForwardB == 2'b01) ? write_back_data : 32'd0));

// data to be forwarded from MEM stage
assign forward_data = (mem_RegWriteSrc == 3'b000) ? mem_alu_result : 
    ((mem_RegWriteSrc == 3'b010) ? mem_pc_plus4 : 
    ((mem_RegWriteSrc == 3'b011) ? mem_branch_target : 
    ((mem_RegWriteSrc == 3'b100) ? mem_imm : 32'd0)));

// jalr LSB clearing
assign jalr_clear = ForwardedA + ex_imm;
assign jalr_target = {jalr_clear[31:1], 1'b0};

// next pc mux
assign pc_plus4 = pc + 32'd4; 
assign pc_next = (PCSrc == 2'b00) ? pc_plus4 : 
    ((PCSrc == 2'b01) ? branch_target : 
    ((PCSrc == 2'b10) ? jalr_target : 32'd0));

// ALU source mux
assign alu_b = ex_ALUSrc ? ex_imm : ForwardedB;

endmodule
// next PC
// PCSrc = 00 (pc_plus4), normal execution
// PCSrc = 01 (branch_target), branch or jal target
// PCSrc = 10 (jalr_target), jalr target

// data to be written to rd (write_data)
// RegWriteSrc = 000 (ALU result)
// RegWriteSrc = 001 (memory source)
// RegWriteSrc = 010 (pc_plus4)
// RegWriteSrc = 011 (branch_target (for auipc))
// RegWriteSrc = 100 (imm(for lui))

// forwared data
// ForwardA = 00 (ex_read_data1) (no forwarding)
// ForwardA = 10 (mem_alu_result)
// ForwardA = 01 (write_back_data)

// ForwardB = 00 (ex_read_data2) (no forwarding)
// ForwardB = 10 (mem_alu_result)
// ForwardB = 01 (write_back_data)

// Flush discards the instructions currently in IF/ID and ID/EX registers
// 2 cycle penalty (pipeline stalls for 2 cycles)