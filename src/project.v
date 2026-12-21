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
wire word, eow, eos;
wire [7:0] rdata;
WordCell wc (
    .clk  (clk),
    .rst  (!rst_n),
    .data (ui_in),
    .load (uio_in[0]),
    .addr (uio_in[4:1]),
    .hit  (),
    .word (word),
    .rdata (rdata)
);
WordBreak wb (
    .clk (clk),
    .rst (!rst_n),
    .data (ui_in),
    .eow (eow),
    .eos (eos)
);



  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out  = uio_in[7] ? rdata : {2'b0, eos, eow, 3'b0, word};
  assign uio_out = 0;
  assign uio_oe  = 0;

  
  wire _unused = &{ena, uio_in[6:5], 1'b0};

endmodule
