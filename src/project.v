/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_tibea211_wordmatch (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

wire [1:0] sel = uio_in[6:5];        // which WordCell LOAD and DEBUG talk to
wire word0, word1, eow, eos;
wire [7:0] rdata0, rdata1, rdata;


WordCell wc0 (
    .clk  (clk),
    .rst  (!rst_n),
    .data (ui_in),
    .load (uio_in[0] && (sel == 2'd0)),   // LOAD only reaches cell 0 when SEL = 0
    .addr (uio_in[4:1]),
    .hit  (),
    .word (word0),                        // pin name: word,  wire: word0
    .rdata (rdata0)                       // pin name: rdata, wire: rdata0
);

WordCell wc1 (
    .clk  (clk),
    .rst  (!rst_n),
    .data (ui_in),
    .load (uio_in[0] && (sel == 2'd1)),   // LOAD only reaches cell 1 when SEL = 1
    .addr (uio_in[4:1]),
    .hit  (),
    .word (word1),                        // pin name: word,  wire: word1
    .rdata (rdata1)                       // pin name: rdata, wire: rdata1
);
assign rdata = (sel == 2'd0) ? rdata0 : rdata1;
WordBreak wb (
    .clk (clk),
    .rst (!rst_n),
    .data (ui_in),
    .eow (eow),
    .eos (eos)
);



  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out  = uio_in[7] ? rdata : {2'b0, eos, eow, 2'b0, word1, word0} ;
  assign uio_out = 0;
  assign uio_oe  = 0;

  
  wire _unused = &{ena, 1'b0};

endmodule
