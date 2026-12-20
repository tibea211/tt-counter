//this is tb_WordCell.v

`timescale 1ns / 1ps
`default_nettype none
module tb_WordCell;
reg clk, rst,  load;  // driven by the test bench
 wire[7:0] hit;
 wire word;
reg [7:0] data;
reg[3:0] addr;
integer words;

wire[7:0] rdata;

    WordCell dut (.clk(clk), .rst(rst), .data(data), .load(load), .addr(addr), 
    .rdata(rdata), .hit(hit), .word(word) );

    always #5 clk = ~clk;   // flip every 5 ns → 10 ns period, rising edges at 5, 15, 25...
    always @(posedge word) words = words +1;
task 
    load_char(input [3:0] a, input [7:0] c);   // name, then its inputs (like ports)
    begin
        addr = a;  // 1. put the address a on addr, and the character c on data, and raise load
        data = c;  // 2. wait 10 ns (one full clock, so exactly one rising edge happens)
        load = 1;  // 3. lower load
    #10 load = 0;
    end
    endtask
initial
 begin
    $dumpfile("WordCell.vcd");
    $dumpvars(0, tb_WordCell);
    addr = 0;
    data = 8'h00;
    clk = 0; rst = 1; load = 0; 
    
    #12 rst = 0;
        load_char(4'd5, "C");   // latch 17-0 ← 'C'
        load_char(4'd6, "A")  ;
        load_char(4'd7, "T")  ; 
        load_char(4'd8, 8'b1110_0000); // mask latch 20: care about positions 5,6,7
        words = 0;
        data = "S"; #10;   // sendd first letter of scat down the data bus
        data = "C"; #10;
        data = "A"; #10;
        data = "T";    #10;  //sending the last char down the bus
        
        data = " "; #30;  // now at 137 ns, in the middle of the word pulse
        if (words !== 1) $display("FAIL: saw %0d CAT matches, expected 1", words);
                // readback: is what we wrote really in there?
        load = 0;
        addr = 5; #1 if (rdata !== "C") $display("FAIL: addr 5 read %c, expected C", rdata);
        addr = 6; #1 if (rdata !== "A") $display("FAIL: addr 6 read %c, expected A", rdata);
        addr = 7; #1 if (rdata !== "T") $display("FAIL: addr 7 read %c, expected T", rdata);
        addr = 8; #1 if (rdata !==  8'b1110_0000) $display("FAIL: mask read %b", rdata);
               // ---- test 2: ISSI in MISSISSIPPI (overlapping matches) ----
        load_char(4'd4, "I");
        load_char(4'd5, "S");
        load_char(4'd6, "S");
        load_char(4'd7, "I");
        load_char(4'd8, 8'b1111_0000);   // care about positions 4-7
        words = 0;
        data = "M"; #10;  // you type the rest: S S I S S I P P I
        data = "I"; #10;
        data = "S"; #10;
        data = "S"; #10;
        data = "I"; #10;
        data = "S"; #10;
        data = "S"; #10;
        data = "I"; #10;
        data = "P"; #10;
        data = "P"; #10;
        data = "I"; #10;  
        data = " "; #100;                // idle while the delay lines empty
        if (words !== 2) $display("FAIL: saw %0d ISSI matches, expected 2", words);
                // ---- test 3: ignore case: "Mississippi" vs uppercase ISSI ----
        load_char(4'd9, 8'b0000_0001);   // cfg: bit 0 = NOCASE
        words = 0;
        data = "M"; #10;
        data = "i"; #10;
        data = "s"; #10;
        data = "s"; #10;
        data = "i"; #10;
        data = "s"; #10;
        data = "s"; #10;
        data = "I"; #10;
        data = "P"; #10;
        data = "p"; #10;
        data = "I"; #10;  
        data = " "; #100;  
        if (words !== 2) $display("FAIL: nocase saw %0d matches, expected 2", words);
    $display ("test done");                         
    #24 $finish;


end
endmodule  