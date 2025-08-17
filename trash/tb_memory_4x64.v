`timescale 1ns/1ps
module tb_memory_4x64;

    reg clk;
    reg Enable, ReadWrite;
    reg [3:0] DataIn;
    reg [5:0] Address;
    wire [3:0] DataOut;

    // Instantiate the Unit Under Test (UUT)
    memory_4x64 uut (
        .clk(clk),
        .Enable(Enable),
        .ReadWrite(ReadWrite),
        .Address(Address),
        .DataIn(DataIn),
        .DataOut(DataOut)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // Waveform
 //   initial begin
        $dumpfile("dump.vcd");
//$dumpvars(0, tb_memory_4x64);
  //  end

    integer i;
    reg [3:0] expected_mem [0:7];

    initial begin
        // Initially disable the memory
        Enable = 0;
        ReadWrite = 0;
        Address = 6'b0;
        DataIn = 4'b0;
        @(posedge clk);

        // --- Write Phase ---
        // Enable the memory for writing
        Enable = 1;
        ReadWrite = 0;
        $display("--- Starting Write Phase ---");

        // Write data to the first 8 memory locations
        for (i = 0; i < 8; i = i + 1) begin
            // Add a small delay to ensure the assignments are stable before the clock edge
            #0.0;
            Address = i;
            DataIn = i + 4;
            expected_mem[i] = i + 4;
            @(posedge clk);
            $display("Writing to Addr %0d: DataIn = %b", i, DataIn);
        end
        $display("--- Write Phase Complete ---");
        @(posedge clk);

        // --- Read Phase ---
        // Enable the memory for reading
        ReadWrite = 1;
        $display("--- Starting Read Phase ---");

        // Read data from the first 8 memory locations
        // We set the address on the negative edge of the clock and check on the positive edge
        // to ensure the combinational output has a full half-cycle to stabilize.
        for (i = 0; i < 8; i = i + 1) begin
            @(negedge clk);
            Address = i;
            @(posedge clk);
            if (DataOut !== expected_mem[i]) begin
                $display("ERROR at Addr %0d: Got %b, Expected %b", i, DataOut, expected_mem[i]);
            end else begin
                $display("PASS at Addr %0d: DataOut = %b, Expected = %b", i, DataOut, expected_mem[i]);
            end
        end
        $display("--- Read Phase Complete ---");

        // Disable the memory and end simulation
        Enable = 0;
        ReadWrite = 0;
        @(posedge clk);
        $finish;
    end
endmodule
