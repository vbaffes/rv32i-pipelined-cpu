module instruction_memory(
    input [31:0] addr,  //address from PC

    output [31:0] instr //actaul instruction
);

reg [31:0] mem [0:63]; // 64 slots of 32 bit width each

assign instr = mem[addr[31:2]];

initial begin
    $readmemh("program.hex", mem);
end

endmodule
