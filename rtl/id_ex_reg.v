module id_ex_reg(
    input clk,
    input reset,
    input stall,                    // stall for hazard detection
    input flush,                    // branch taken, discard current instruction
    input [2:0] id_func3,           // func3 part of id_instr              (part of id_instr)
    input id_func7_5,               // func7_5 part of id_instr            (part of id_instr)
    input [31:0] id_pc,             // pc from IF/ID reg                   (IF/ID output)
    input [31:0] id_pc_plus4,       // pc_plus4 from IF/ID reg             (IF/ID output)
    input [4:0] id_rs1,             // rs1 from IF/ID reg                  (part of id_instr)
    input [4:0] id_rs2,             // rs2 from IF/ID reg                  (part of id_instr)
    input [4:0] id_rd,              // rd from IF/ID reg                   (part of id_instr)
    input [31:0] id_read_data1,     // read_data1 from register file       (reg file output)
    input [31:0] id_read_data2,     // read_data2 from register file       (reg file output)
    input [31:0] id_imm,            // immediate from imm gen (ID stage)   (imm gen output)

    // signal outputs of main control as inputs for holding
    input id_RegWrite,
    input id_ALUSrc,
    input id_MemRead,
    input id_MemWrite,
    input id_jal_flag,
    input id_jalr_flag,
    input [2:0] id_RegWriteSrc,
    input id_Branch,    
    input [1:0] id_ALUOp,

    // inputs of ID/EX reg ready for the next stage
    output reg [2:0] ex_func3,
    output reg ex_func7_5, 
    output reg [31:0] ex_pc, 
    output reg [31:0] ex_pc_plus4,                            
    output reg [4:0] ex_rs1,             
    output reg [4:0] ex_rs2,             
    output reg [4:0] ex_rd,              
    output reg [31:0] ex_read_data1,     
    output reg [31:0] ex_read_data2,     
    output reg [31:0] ex_imm,            

    // signals of main control ready for the next stage
    output reg ex_RegWrite,
    output reg ex_ALUSrc,
    output reg ex_MemRead,
    output reg ex_MemWrite,
    output reg ex_jal_flag,
    output reg ex_jalr_flag,
    output reg [2:0] ex_RegWriteSrc,
    output reg ex_Branch,    
    output reg [1:0] ex_ALUOp
);

always @(posedge clk) begin
    if (reset || stall || flush) begin       // stall and flush behaves like reset in the ID/EX reg
        ex_func3 <= 3'b0;
        ex_func7_5 <= 1'b0; 
        ex_pc <= 32'b0;  
        ex_pc_plus4 <= 32'b0;                    
        ex_rs1 <= 5'b0;             
        ex_rs2 <= 5'b0;             
        ex_rd <= 5'b0;              
        ex_read_data1 <= 32'b0;     
        ex_read_data2 <= 32'b0;     
        ex_imm <= 32'b0;           
        ex_RegWrite <= 1'b0;
        ex_ALUSrc <= 1'b0;
        ex_MemRead <= 1'b0;
        ex_MemWrite <= 1'b0;
        ex_jal_flag <= 1'b0;
        ex_jalr_flag <= 1'b0;
        ex_RegWriteSrc <= 3'b0;
        ex_Branch <= 1'b0;    
        ex_ALUOp <= 2'b0; 
    end
    else begin
        ex_func3 <= id_func3;      
        ex_func7_5 <= id_func7_5;        
        ex_pc <= id_pc; 
        ex_pc_plus4 <= id_pc_plus4;                    
        ex_rs1 <= id_rs1;            
        ex_rs2 <= id_rs2;            
        ex_rd <= id_rd;             
        ex_read_data1 <= id_read_data1;    
        ex_read_data2 <= id_read_data2;   
        ex_imm <= id_imm;          
        ex_RegWrite <= id_RegWrite;
        ex_ALUSrc <= id_ALUSrc;
        ex_MemRead <= id_MemRead;
        ex_MemWrite <= id_MemWrite;
        ex_jal_flag <= id_jal_flag;
        ex_jalr_flag <= id_jalr_flag;
        ex_RegWriteSrc <= id_RegWriteSrc;
        ex_Branch <= id_Branch;  
        ex_ALUOp <= id_ALUOp;
    end
end

endmodule