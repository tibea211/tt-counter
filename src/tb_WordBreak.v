//this is tb_WordBreak.v

`timescale 1ns / 1ps
`default_nettype none
module tb_WordBreak;
reg clk, rst ;  // driven by the test bench
reg [7:0] data;
wire eow, eos;
integer eows, eoss;



always @(posedge eow)
eows = eows+1;
always @(posedge eos) 
eoss = eoss+1;

    WordBreak dut ( .clk(clk), .rst(rst), .data(data), .eos(eos), .eow(eow));

always #5 clk = ~clk;   // flip every 5 ns → 10 ns period, rising edges at 5, 15, 25...


initial 
begin
    $dumpfile("WordBreak.vcd");
    $dumpvars(0, tb_WordBreak);
    
    data = 8'h00;
    clk = 0; rst = 1; 
    
#12 rst = 0;
eows = 0; eoss = 0;
data = "H"; #10;
data = "i"; #10;
data = ","; #10;
data = " "; #10;
data = "H"; #10;
data = "O"; #10;
data = "W"; #10;
data = " "; #10;
data = "R"; #10;
data = " "; #10;
data = "U"; #10;
data = "?"; #10;
data = " "; #20;  //trailing space and idle time

 if (eows !== 4) $display("FAIL: eow count = %0d, expected 4", eows);
    if (eoss !== 1) $display("FAIL: eos count = %0d, expected 1", eoss);

    
           $display("eows=%0d eoss=%0d", eows, eoss);
    $display ("test done");                         
 $finish;


end
endmodule  