module alu_tb;
    reg  [31:0] A, B;
    reg  [2:0]  ALUcontrol;
    wire [31:0] result;
    wire        zero;
    integer     errors;

    alu dut (.A(A), .B(B), .ALUcontrol(ALUcontrol),
             .result(result), .zero(zero));

    // waits for the ALU to settle, then compares to the expected values
    task check(input [31:0] exp_result, input exp_zero, input [8*20:1] name);
    begin
        #10;
        if (result !== exp_result || zero !== exp_zero) begin
            $display("FAIL: %0s  got %h (zero=%b), expected %h (zero=%b)",
                     name, result, zero, exp_result, exp_zero);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        errors = 0;

        // add
        A = 32'd5;        B = 32'd3;  ALUcontrol = 3'b000;
        check(32'd8, 1'b0, "add");
        A = 32'hFFFFFFFF; B = 32'd1;  ALUcontrol = 3'b000;
        check(32'd0, 1'b1, "add wraparound");
        A = 32'h7FFFFFFF; B = 32'd1;  ALUcontrol = 3'b000;
        check(32'h80000000, 1'b0, "add overflow");

        // sub
        A = 32'd10;       B = 32'd4;  ALUcontrol = 3'b001;
        check(32'd6, 1'b0, "sub");
        A = 32'd3;        B = 32'd5;  ALUcontrol = 3'b001;
        check(32'hFFFFFFFE, 1'b0, "sub negative");
        A = 32'd7;        B = 32'd7;  ALUcontrol = 3'b001;
        check(32'd0, 1'b1, "sub equal (zero)");

        // and / or
        A = 32'hF0F0F0F0; B = 32'h0FF0FF00; ALUcontrol = 3'b010;
        check(32'h00F0F000, 1'b0, "and");
        A = 32'hF0F0F0F0; B = 32'h0FF0FF00; ALUcontrol = 3'b011;
        check(32'hFFF0FFF0, 1'b0, "or");

        // unused control code
        A = 32'd5;        B = 32'd3;  ALUcontrol = 3'b111;
        check(32'd0, 1'b1, "default");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule