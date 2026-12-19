

// Char_17_0.v. this is the basic building block
`timescale 1ns / 1ps
`default_nettype none
// Character match cell (from the patent)
module Char_17_0 (
    input  wire clk,
    input  wire rst,
    input wire [7:0] data,
    input wire load,
    input wire nocase,
    output wire match,
    output wire  [7:0] q
    );
    reg  [7:0] query;   // latch 17-0: the stored character
    wire [7:0] same;
//purpose of char is to store a char from the bus
always @(posedge clk) begin
    if (rst) 
    query <= 8'h00;
else if (load)
   query <= data; 
end

// comparing bit by bit: 
assign same = ~(query ^ data);
// all eight bits are ewqual means inverted 19-0
assign match = &(same | (nocase ? 8'h20 : 8'h00));   // nocase forces bit 5 to "same"
assign q = query;
endmodule
