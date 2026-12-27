module ex_mem_reg(
    input clk,
    input reset,
    
    input [2:0] ex_func3,       // func3 for store and load instructions identification
    
    // main control signals needed for Memory and WriteBack stages
    input ex_RegWrite,
    input ex_MemRead,
    input ex_MemWrite,

    input [2:0] ex_RegWriteSrc, // RegWriteSrc mux selector
    input [4:0] ex_rd,          // destination register for RegWriteSrc options

    // RegWriteSrc mux selections for rd write
    input [31:0] ex_alu_result,
    input [31:0] ex_read_data2, // forwarded value or not
    input [31:0] ex_pc_plus4,
    input [31:0] ex_branch_target,
    input [31:0] ex_imm,

    // outputs
    output reg [2:0] mem_func3,

    output reg mem_RegWrite,
    output reg mem_MemRead,
    output reg mem_MemWrite, 

    output reg [2:0] mem_RegWriteSrc,                               
    output reg [4:0] mem_rd,

    output reg [31:0] mem_alu_result,                 
    output reg [31:0] mem_read_data2, 
    output reg [31:0] mem_pc_plus4,
    output reg [31:0] mem_branch_target,    
    output reg [31:0] mem_imm             
);

always @(posedge clk) begin
    if (reset) begin
        mem_func3 <= 3'b0;
        mem_RegWrite <= 1'b0;
        mem_MemRead <= 1'b0;
        mem_MemWrite <= 1'b0;
        mem_RegWriteSrc <= 3'b0;    
        mem_rd <= 5'b0;               
        mem_alu_result <= 32'b0;
        mem_read_data2 <= 32'b0;                 
        mem_pc_plus4 <= 32'b0;
        mem_branch_target <= 32'b0;                   
        mem_imm <= 32'b0;                 
    end
    else begin
        mem_func3 <= ex_func3;
        mem_RegWrite <= ex_RegWrite;
        mem_MemRead <= ex_MemRead;
        mem_MemWrite <= ex_MemWrite;
        mem_RegWriteSrc <= ex_RegWriteSrc;    
        mem_rd <= ex_rd;               
        mem_alu_result <= ex_alu_result;
        mem_read_data2 <= ex_read_data2;                 
        mem_pc_plus4 <= ex_pc_plus4;
        mem_branch_target <= ex_branch_target;                   
        mem_imm <= ex_imm;
    end
end

endmodule