module data_memory(
    input clk,
    input [2:0] func3,
    input [31:0] addr, //address to write to or read from
    input [31:0] write_data, //data to be written
    input MemWrite, //write flag
    input MemRead, //read flag

    output reg [31:0] read_data //contents of address in mem 

);

reg [31:0] mem [0:63]; //64 slots of 32 bit width each

// initialize memory with all zeros
integer i;
initial begin
    for (i = 0; i < 64; i = i + 1)
        mem[i] = 32'b0;
end

// no misalignment handling
wire [7:0] byte_sel = mem[addr[31:2]][addr[1:0]*8 +: 8];
wire [15:0] half_sel = mem[addr[31:2]][addr[1]*16 +: 16];

always @(*) begin
    if (MemRead)
        case (func3)
            3'b000: read_data = { {24{byte_sel[7]}}, byte_sel};   // lb
            3'b001: read_data = { {16{half_sel[15]}}, half_sel }; // lh
            3'b010: read_data = mem[addr[31:2]];                  // lw
            3'b100: read_data = { 24'b0, byte_sel };              // lbu
            3'b101: read_data = { 16'b0, half_sel };              // lhu   
            default: read_data = 32'b0;
        endcase
    else
        read_data = 32'b0;
end   


always @(posedge clk) begin
    if (MemWrite)
        case (func3)
            3'b000: mem[addr[31:2]][addr[1:0]*8 +: 8] <= write_data[7:0];   // sb
            3'b001: mem[addr[31:2]][addr[1]*16 +: 16] <= write_data[15:0];  // sh
            3'b010: mem[addr[31:2]] <= write_data;                          // sw
        endcase
end

endmodule
