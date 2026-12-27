module forwarding_unit(
    input [4:0] ex_rs1,     // rs1 from ID/EX reg
    input [4:0] ex_rs2,     // rs2 from ID/EX reg
    input [4:0] mem_rd,     // rd from EX/MEM reg
    input mem_RegWrite,     // RegWrite signal from EX/MEM reg
    input [4:0] wb_rd,      // rd from MEM/WB reg     
    input wb_RegWrite,      // RegWrite signal from MEM/WB reg

    output [1:0] ForwardA,  // selector for ALU input A (rs1)
    output [1:0] ForwardB  // selector for ALU input B (rs2)
);

// check MEM before WB to hold the most recent result

assign ForwardA = (mem_RegWrite && (mem_rd != 5'd0) && (mem_rd == ex_rs1)) ? 2'b10 :
                  (wb_RegWrite && (wb_rd != 5'd0) && (wb_rd == ex_rs1))    ? 2'b01 : 2'b00;

assign ForwardB = (mem_RegWrite && (mem_rd != 5'd0) && (mem_rd == ex_rs2)) ? 2'b10 :
                  (wb_RegWrite && (wb_rd != 5'd0) && (wb_rd == ex_rs2))    ? 2'b01 : 2'b00;                  

endmodule

// ForwardA = 00 (ex_read_data1) (no forwarding)
// ForwardA = 10 (mem_alu_result)
// ForwardA = 01 (write_back_data)

// ForwardB = 00 (ex_read_data2) (no forwarding)
// ForwardB = 10 (mem_alu_result)
// ForwardB = 01 (write_back_data)
