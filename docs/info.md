<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

The design adds the 8-bit value on the dedicated inputs (A) to the 8-bit value on the bidirectional pins (B), which are configured as inputs. The 8-bit sum appears on the dedicated outputs, and any carry out of bit 7 is discarded.

## How to test

Drive an 8-bit value onto ui[7:0] and another onto uio[7:0]. Read uo[7:0] and check that it equals (A + B) mod 256.
