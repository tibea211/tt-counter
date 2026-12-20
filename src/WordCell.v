// this is verilog file WordCell.v creating 8 latches
`timescale 1ns / 1ps
`default_nettype none
module WordCell (
    input  wire clk,
    input  wire rst,
    input wire [7:0] data,
    input wire load,
    input wire [3:0] addr,   // which latch to load 0-7 character latches, 8 = mask latch
    
    output wire [7:0] hit ,    // one match signal per latch: hit[0] from 17-0
    output wire word,
    output wire [7:0] rdata

    );  // end of port list

    
   wire [63:0] chars; // all 8 latches side by side
   reg [7:0] cfg;     //config register
    genvar i;       // declaration first 
    generate
        for (i = 0; i < 8; i = i + 1)
        begin : ch
            Char_17_0 c(
            .clk  (clk),
            .rst  (rst),
            .data (data),                       // every cell watches the same bus 111a
            .load (load && (addr == i)),     // decoder 16: only loads when the address is i
            .nocase(cfg[0]),
            .match(hit[i]),             // this cell's answer → bit i of hit
            .q (chars[i*8 +: 8])       //this latch's stored char -> its 8bit slot in chars        
);
        


        end
    endgenerate
      
    reg [7:0] mask;
    reg [7:0] s;      // s[i] = 1: characters up to position i have matched

    always @(posedge clk)                 // mask latch, addr 8
        if (rst) mask <= 8'h00;
        else if (load && addr == 4'd8) mask <= data;   // decoder output CE8

    always @(posedge clk)                 // config register, addr 9
        if (rst) cfg <= 8'h00;
        else if (load && addr == 4'd9) cfg <= data;    // decoder output CE9

    always @(posedge clk)                 // token chain
        if (rst) s <= 0;
        else s <= {s[6:0], 1'b1} & (hit | ~mask);

    assign word = s[7];

    assign rdata = (addr == 4'd8)  ? mask :                      // 8  → mask
                   (addr == 4'd9)  ? cfg  :                      // 9  → config
                   (addr == 4'd10) ? s    :                      // 10 → token chain
                   (addr <  4'd8)  ? chars[addr[2:0]*8 +: 8] :   // 0-7 → that character
                                     8'h00;                      // anything else → 0
endmodule

