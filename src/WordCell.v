// this is verilog file WordCell.v creating 8 latches
`timescale 1ns / 1ps
`default_nettype none
module WordCell (
    input  wire clk,
    input  wire rst,
    input wire [7:0] data,
    input wire load,
    input wire [3:0] addr,   // which latch to load 0-7 character latches, 8 = mask latch
    input wire nocase,        // 1 = ignore case on all 8 latches
    output wire [7:0] hit ,    // one match signal per latch: hit[0] from 17-0
    output wire word
    );  // end of port list

    wire [7:0] dly;  //delayed hits
   
    genvar i;       // declaration first 
    generate
        for (i = 0; i < 8; i = i + 1)
        begin : ch
            Char_17_0 c(
            .clk  (clk),
            .rst  (rst),
            .data (data),                       // every cell watches the same bus 111a
            .load (load && (addr == i)),     // decoder 16: only loads when the address is i
            .nocase(nocase),
            .match(hit[i])                      // this cell's answer → bit i of hit
);
        reg [7-i:0] d23 ;   //register 23-i (8-i) flip-flops
        always @(posedge clk)
            if (rst) d23 <= 0;
            else d23 <= (d23 << 1) | hit[i];  //shift one stage, hit[i] enters at bit 0
        assign dly[i] = d23[7-i];               //end of the line -> gate 23-8


        end
    endgenerate
        reg [7:0] mask;
        always @(posedge clk)
            if (rst) mask <= 8'h00;
            else if (load && addr == 4'd8) mask <=data; //decoder output CE8
    assign word = &(dly | ~mask);   //gates 22 + 23-8: all 8 delayed hits at once
    endmodule

