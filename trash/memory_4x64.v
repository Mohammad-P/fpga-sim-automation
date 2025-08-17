module memory_4x64 (
    input clk,
    input Enable,
    input ReadWrite,            // 0 = write, 1 = read
    input [5:0] Address,
    input [3:0] DataIn,
    output [3:0] DataOut
);
    reg [3:0] mem [0:63];     // 64 locations, 4-bit wide

    // Write: clocked
    always @(posedge clk) begin
      if (Enable ==1) begin
        if (ReadWrite == 0) 
            mem[Address] <= DataIn;
        end
    end
    

    // Read: asynchronous/combinational
  assign DataOut = (Enable && ReadWrite) ? mem[Address] : 4'bzzzz;
endmodule
