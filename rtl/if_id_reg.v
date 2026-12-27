module if_id_reg(
    input clk,
    input reset,
    input stall,                    // flag for hazard detection
    input flush,                    // branch taken, discard current instruction
    input [31:0] if_pc,             // pc at IF stage
    input [31:0] if_instr,          // instr at IF stage
    input [31:0] if_pc_plus4,       // pc_plus4 computed in IF stage

    output reg [31:0] id_pc,        // pc ready for ID stage 
    output reg [31:0] id_instr,     // instr ready for ID stage
    output reg [31:0] id_pc_plus4   // pc_plus4 passes through (needed at WB stage for RegWriteSrc mux)
);

always @(posedge clk) begin
    if (reset || flush) begin
        id_pc <= 32'b0;
        id_instr <= 32'b0;
        id_pc_plus4 <= 32'b0;
    end   
    else if (stall) begin           // retain the same values (stall for 1 cycle)
        id_pc <= id_pc;             
        id_instr <= id_instr;       
        id_pc_plus4 <= id_pc_plus4;
    end
    else begin                      // while reset or flush is inactive
        id_pc <= if_pc;             // id_pc holds the pc value
        id_instr <= if_instr;       // id_instr holds the instr value
        id_pc_plus4 <= if_pc_plus4; // needed for WB stage
    end
end

endmodule