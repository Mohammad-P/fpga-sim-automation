`timescale 1ns/1ps
module tb_memory_4x64;
    logic clk=0, we=0;
    logic [1:0] addr=0;
    logic [63:0] din=0, dout;

    memory_4x64 dut(.clk(clk), .we(we), .addr(addr), .din(din), .dout(dout));

    always #5 clk = ~clk;
    integer seed = 0;
    initial begin
         if ($value$plusargs("SEED=%d", seed))
             $display("INFO: Using SEED=%0d", seed);
         if ($test$plusargs("VERBOSE"))
             $display("INFO: VERBOSE enabled");
        end
    task write(input [1:0] a, input [63:0] v);
        @(negedge clk);
        addr <= a; din <= v; we <= 1;
        @(negedge clk);
        we <= 0;
    endtask

    task check(input [1:0] a, input [63:0] exp);
        @(negedge clk);
        addr <= a;
        #1;
        if (dout === exp) begin
            $display("PASS: Addr %0d => DataOut = %016h", a, dout);
        end else begin
            $display("ERROR: Addr %0d => Got %0h, Expected %0h", a, dout, exp);
        end
    endtask

    initial begin
        // init
        repeat (2) @(negedge clk);
        // write pattern
        write(0, 64'h0102030405060708);
        write(1, 64'h1111111111111111);
        write(2, 64'h2222222222222222);
        write(3, 64'h3333333333333333);

        // checks
        check(0, 64'h0102030405060708);
        check(1, 64'h1111111111111111);
        check(2, 64'h2222222222222222);
        check(3, 64'h3333333333333333);

        // finish cleanly
        #10;
        $finish;
    end
endmodule
