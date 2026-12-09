// this is src/WordBreak.v
`timescale 1ns / 1ps
`default_nettype none

module WordBreak (

input  wire clk,
input  wire rst, 
input wire [7:0] data,

output wire eow,
output wire eos
  
);
wire is_word = ((data >= "A" && data <= "Z") || (data >= "a" && data <= "z" )||
    (data >= "0" && data <= "9" )|| data == "'" );

  reg in_word;
  always @(posedge clk)
      if (rst) in_word <= 0;
      else     in_word <= is_word;
  assign eow = in_word && !is_word;    
   
wire is_term = ((data == ".") || (data == "!") || (data == "?" ));

  reg in_sent;
  always @(posedge clk)
      if (rst)          in_sent <= 0;
      else if (is_word) in_sent <= 1;   // a word started → a sentence is open
      else if (eos) in_sent <= 0;
       

      assign eos = in_sent && is_term;

endmodule
                    