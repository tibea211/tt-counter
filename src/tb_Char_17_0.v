// this is tb_Char_17_0.v
`timescale 1ns / 1ps
`default_nettype none
module tb_Char_17_0;
reg clk, rst,  load;  // driven by the test bench
wire match;
reg [7:0] data;


    Char_17_0 dut (.clk(clk), .rst(rst), .data(data), .match(match), .load(load), .nocase(1'b0));

     always #5 clk = ~clk;   // flip every 5 ns → 10 ns period, rising edges at 5, 15, 25...

initial
 begin
    $dumpfile("Char_17_0.vcd");
    $dumpvars(0, tb_Char_17_0);
    clk = 0; rst = 1; load = 0; data = 8'h00;
    #12 rst = 0;
    data = 8'h41; load = 1;
    
    #10 load = 0;
    data = "B";
    #2 if (match !== 1'b0) $display("FAIL at t=%0t: data=%c match=%b, expected 0", $time, data, match);
                                 // t=24: B ≠ A, so match should be 0
    data = 8'H41;
    #2 if (match !== 1'b1) $display("FAIL at t=%0t: data=%c match=%b, expected 1", $time, data, match);
                                // t = 26 A = A so match should be 1
    $display ("test done");                         
    #24 $finish;


end
endmodule  

