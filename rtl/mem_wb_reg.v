module mem_wb_reg(
    input clk,
    input reset,
       
    input mem_RegWrite,          // main control signal needed for WriteBack stage
    input [2:0] mem_RegWriteSrc, // RegWriteSrc mux selector
    input [4:0] mem_rd,          // destination register for RegWriteSrc options

    // RegWriteSrc mux selections for rd write
    input [31:0] mem_alu_result,
    input [31:0] mem_read_data_mem, // new input obtained at Memory stage
    input [31:0] mem_pc_plus4,      // needed for RegWriteSrc mux
    input [31:0] mem_branch_target,
    input [31:0] mem_imm,

    // outputs
    output reg wb_RegWrite,          
    output reg [2:0] wb_RegWriteSrc, 
    output reg [4:0] wb_rd,          

    output reg [31:0] wb_alu_result,
    output reg [31:0] wb_read_data_mem,
    output reg [31:0] wb_pc_plus4,
    output reg [31:0] wb_branch_target,
    output reg [31:0] wb_imm
);

always @(posedge clk) begin
    if (reset) begin
        wb_RegWrite <= 1'b0;
        wb_RegWriteSrc <= 3'b0;    
        wb_rd <= 5'b0;               
        wb_alu_result <= 32'b0;
        wb_read_data_mem <= 32'b0;                 
        wb_pc_plus4 <= 32'b0;
        wb_branch_target <= 32'b0;                   
        wb_imm <= 32'b0;                 
    end
    else begin
        wb_RegWrite <= mem_RegWrite;
        wb_RegWriteSrc <= mem_RegWriteSrc; 
        wb_rd <= mem_rd;               
        wb_alu_result <= mem_alu_result;
        wb_read_data_mem <= mem_read_data_mem;                 
        wb_pc_plus4 <= mem_pc_plus4;
        wb_branch_target <= mem_branch_target;                   
        wb_imm <= mem_imm;
    end
end

endmodule