// this is verilog file WordCell.v creating 8 latches
`timescale 1ns / 1ps
`default_nettype none
module WordCell (
    input  wire clk,
    input  wire rst,
    input wire [7:0] data,
    input wire load,
    input wire [2:0] addr,   // which latch to load 0-7 address
    output wire [7:0] hit     // one match signal per latch: hit[0] from 17-0
    
    );  // end of port list

    genvar i;       // declaration first 
    generate
        for (i = 0; i < 8; i = i + 1)
        begin : ch
            Char_17_0 c(
            .clk  (clk),
            .rst  (rst),
            .data (data),                       // every cell watches the same bus 111a
            .load (load && (addr == i)),     // decoder 16: only loads when the address is i
            .match(hit[i])                      // this cell's answer → bit i of hit
);
        end
    endgenerate






    endmodule

