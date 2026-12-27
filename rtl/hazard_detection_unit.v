module hazard_detection_unit(
    input ex_MemRead,       // MemRead from EX stage
    input [4:0] ex_rd,      // rd from EX stag
    input [4:0] id_rs1,     // rs1 from ID stage
    input [4:0] id_rs2,     // rs2 from ID stage
    
    output stall
);

assign stall = ((ex_MemRead == 1'b1) && (ex_rd != 5'd0) && ((ex_rd == id_rs1) || (ex_rd == id_rs2))) ? 1'b1 : 1'b0;

endmodule