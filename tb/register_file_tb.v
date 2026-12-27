module register_file_tb;
    reg         clk = 0;
    reg  [4:0]  rs1, rs2, rd;
    reg  [31:0] write_data;
    reg         RegWrite;
    wire [31:0] read_data1, read_data2;
    integer     errors = 0;

    register_file dut (.clk(clk), .rs1(rs1), .rs2(rs2), .rd(rd),
                       .write_data(write_data), .RegWrite(RegWrite),
                       .read_data1(read_data1), .read_data2(read_data2));

    // clock: flips every 5 time units
    always #5 clk = ~clk;

    // sets up a write, waits for a clock edge to store it, then turns writing off
    task write_reg(input [4:0] r, input [31:0] v);
    begin
        @(negedge clk);
        rd = r; write_data = v; RegWrite = 1;
        @(negedge clk);
        RegWrite = 0;
    end
    endtask

    // compares both read outputs to the expected values
    task check(input [31:0] exp1, input [31:0] exp2, input [8*30:1] name);
    begin
        #1;
        if (read_data1 !== exp1 || read_data2 !== exp2) begin
            $display("FAIL: %0s  got %h %h, expected %h %h",
                     name, read_data1, read_data2, exp1, exp2);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, register_file_tb);
        RegWrite = 0; rd = 0; write_data = 0; rs1 = 0; rs2 = 0;

        // 1. write two registers, read them back together
        write_reg(5, 32'hAAAA0005);
        write_reg(6, 32'hBBBB0006);
        rs1 = 5; rs2 = 6;
        check(32'hAAAA0005, 32'hBBBB0006, "write and read two regs");

        // 2. writing to x0 must have no effect
        write_reg(0, 32'hFFFFFFFF);
        rs1 = 0; rs2 = 0;
        check(32'h0, 32'h0, "x0 stays zero");

        // 3. RegWrite = 0 must not change anything
        @(negedge clk);
        rd = 5; write_data = 32'h0000DEAD; RegWrite = 0;
        @(negedge clk);
        rs1 = 5; rs2 = 5;
        check(32'hAAAA0005, 32'hAAAA0005, "no write when RegWrite=0");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule