module register_file(
    input clk,
    input [4:0] rs1,         //source register 1
    input [4:0] rs2,         //source register 2
    input [4:0] rd,          //destination register
    input [31:0] write_data, //data to be written in rd
    input RegWrite,          //control for writting or not

    output [31:0] read_data1,//contents of rs1
    output [31:0] read_data2 //contents of rs2

);
reg [31:0] regs [0:31];  // register bank. 32 regs 32-bit wide

// match contents of rs1 and rs2 to read_data1 and read_data2
// x0 is hardwired at 
// if RegWrite is active, and a reg needs the writeback value
// pass it on immediately before the clock edge
// (forwarding WB -> ID)

assign read_data1 = (rs1 == 5'd0)               ? 32'b0 : 
                    (RegWrite && (rd == rs1))   ? write_data :
                                                  regs[rs1]; 

assign read_data2 = (rs2 == 5'd0)               ? 32'b0 : 
                    (RegWrite && (rd == rs2))   ? write_data :
                                                  regs[rs2]; 
                                                  
always @(posedge clk) begin
    if (RegWrite && (rd != 0))
        regs[rd] <= write_data; //if write is enabled and rd is not x0, write data to rd
end

endmodule
