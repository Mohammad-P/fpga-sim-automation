`timescale 1ns/1ps
module memory_4x64 (
    input        clk,
    input        we,
    input  [1:0] addr,
    input  [63:0] din,
    output [63:0] dout
);
    // 4 words of 64-bit memory
    reg [63:0] mem [0:3];

    // synchronous write
    always @(posedge clk) begin
        if (we) mem[addr] <= din;
    end

    // async read (simple for demo)
    assign dout = mem[addr];
endmodule
