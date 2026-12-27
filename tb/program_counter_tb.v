module program_counter_tb;
    reg         clk = 0;
    reg         reset;
    reg  [31:0] pc_next;
    wire [31:0] pc;
    integer     errors = 0;

    program_counter dut (.clk(clk), .reset(reset),
                         .pc_next(pc_next), .pc(pc));

    // clock: flips every 5 time units
    always #5 clk = ~clk;

    task check(input [31:0] expected, input [8*30:1] name);
    begin
        if (pc !== expected) begin
            $display("FAIL: %0s  got %h, expected %h", name, pc, expected);
            errors = errors + 1;
        end else
            $display("PASS: %0s", name);
    end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, program_counter_tb);

        // 1. reset forces pc to 0, even though pc_next is something else
        reset = 1; pc_next = 32'd100;
        @(posedge clk); #1;
        check(32'd0, "reset forces 0");

        // 2. pc follows pc_next after a clock edge
        @(negedge clk);
        reset = 0; pc_next = 32'd4;
        #1; check(32'd0, "holds before the edge");
        @(posedge clk); #1;
        check(32'd4, "loads pc_next");

        // 3. pc holds its value until the next edge
        @(negedge clk);
        pc_next = 32'd8;
        #1; check(32'd4, "holds between edges");
        @(posedge clk); #1;
        check(32'd8, "follows pc_next again");

        // 4. reset in the middle of a run
        @(negedge clk);
        reset = 1;
        @(posedge clk); #1;
        check(32'd0, "reset mid-run");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule