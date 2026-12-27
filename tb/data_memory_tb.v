module data_memory_tb;
    reg         clk = 0;
    reg  [31:0] addr, write_data;
    reg         MemWrite, MemRead;
    wire [31:0] read_data;
    integer     errors = 0;

    data_memory dut (.clk(clk), .addr(addr), .write_data(write_data),
                     .MemWrite(MemWrite), .MemRead(MemRead),
                     .read_data(read_data));

    // clock: flips every 5 time units
    always #5 clk = ~clk;

    // stores a value: set up inputs, hold them across one rising edge, then stop writing
    task write_mem(input [31:0] a, input [31:0] v);
    begin
        @(negedge clk);
        addr = a; write_data = v; MemWrite = 1;
        @(negedge clk);
        MemWrite = 0;
    end
    endtask

    // reads an address and compares with the expected value
    task read_check(input [31:0] a, input [31:0] expected, input [8*30:1] name);
    begin
        addr = a; MemRead = 1;
        #1;
        if (read_data !== expected) begin
            $display("FAIL: %0s  got %h, expected %h", name, read_data, expected);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, data_memory_tb);
        addr = 0; write_data = 0; MemWrite = 0; MemRead = 0;

        // 1. memory starts zeroed
        read_check(32'd0, 32'h00000000, "initial value is 0");

        // 2. write and read back
        write_mem(32'd0, 32'hDEADBEEF);
        read_check(32'd0, 32'hDEADBEEF, "write then read addr 0");

        // 3. addresses 4 and 8 are separate words (divide-by-4 works)
        write_mem(32'd4, 32'h11111111);
        write_mem(32'd8, 32'h22222222);
        read_check(32'd4, 32'h11111111, "addr 4");
        read_check(32'd8, 32'h22222222, "addr 8");
        read_check(32'd0, 32'hDEADBEEF, "addr 0 untouched");

        // 4. MemWrite = 0 must not change anything
        @(negedge clk);
        addr = 32'd4; write_data = 32'hFFFFFFFF; MemWrite = 0;
        @(negedge clk);
        read_check(32'd4, 32'h11111111, "no write when MemWrite=0");

        // 5. MemRead = 0 gives 0 on the output
        addr = 32'd4; MemRead = 0;
        #1;
        if (read_data !== 32'h0) begin
            $display("FAIL: MemRead=0 should output 0, got %h", read_data);
            errors = errors + 1;
        end else
            $display("PASS: output is 0 when MemRead=0");

        // 6. overwrite an existing word
        write_mem(32'd4, 32'h33333333);
        read_check(32'd4, 32'h33333333, "overwrite addr 4");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule