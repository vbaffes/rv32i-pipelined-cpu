module program_counter(
    input clk,
    input reset,
    input stall,         // flag for hazard detection
    input [31:0] pc_next, //next 

    output reg [31:0] pc  //current instruction address
);

always @(posedge clk) begin
    if (reset)
        pc <= 32'b0;
    else if (stall)     // retain the same value (stall for 1 cycle)
        pc <= pc;
    else
        pc <= pc_next;
end

endmodule