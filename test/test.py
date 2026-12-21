# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0


import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


async def load(dut, addr, value, sel = 0):
    dut.ui_in.value = value                  # character (or mask) on the data pins
    dut.uio_in.value = (sel << 5) | (addr << 1) | 1   # SEL on bits 6..5, ADDR on 4..1, LOAD on 0
    await ClockCycles(dut.clk, 1)            # one clock: the latch grabs it
    dut.uio_in.value = 0                     # LOAD back to 0


async def stream(dut, text, pin=0):
    words = 0
    for ch in text + "   ":                  # the text, plus 3 trailing spaces
        dut.ui_in.value = ord(ch)            # ord("C") = 67, the ASCII code
        await ClockCycles(dut.clk, 1)        # one character per clock
        if int(dut.uo_out.value) & (1 << pin):  # pin 0 = WORD, 4 = EOW, 5 = EOS    # 
            words += 1
    return words

async def read(dut, addr):
    dut.uio_in.value = (1 << 7) | (addr << 1)   # DEBUG=1 on bit 7, ADDR on bits 4..1, LOAD=0
    await ClockCycles(dut.clk, 1)               # give it a moment to settle
    value = int(dut.uo_out.value)               # the 8 output pins now show that register
    dut.uio_in.value = 0                        # DEBUG back off
    return value


@cocotb.test()
async def test_project(dut):
    dut._log.info("Start")

    # Set the clock period to 10 us (100 KHz)
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    dut._log.info("Test project behavior")

    
    # Load CAT right-aligned: last letter in position 7
    await load(dut, 5, ord("C"))
    await load(dut, 6, ord("A"))
    await load(dut, 7, ord("T"))                                    
    await load(dut, 8, 0b1110_0000)         # mask: care about positions 5,6,7

    n = await stream(dut, "SCAT")
    assert n == 1, f"CAT in SCAT: saw {n}, expected 1"
    n = await stream(dut, "COT CAT CATCAT")
    assert n == 3, f"saw {n}, expected 3"

    # Readback through the real pins (DEBUG mode)
    assert await read(dut, 5) == ord("C"), "addr 5 should read back C"
    assert await read(dut, 6) == ord("A"),      "addr 6 should read back A"
    assert await read(dut, 7) == ord("T"), "addr 7 should read back T"
    assert await read(dut, 8) ==  0b1110_0000   # "mask should read back 1110_0000"

    # WordBreak through the real pins
    n = await stream(dut, "Hi, HOW R U?", pin=4)
    assert n == 4, f"EOW: saw {n}"
    n = await stream(dut, "Hi, HOW R U?", pin=5)
    assert n == 1, f"EOS: saw {n}"
    # Second WordCell: DOG in cell 1 (SEL=1); cell 0 still holds CAT
    await load(dut, 5, ord("D"), sel=1)
    await load(dut, 6, ord("O"), sel=1)
    await load(dut, 7, ord("G"), sel=1)
    await load(dut, 8, 0b1110_0000, sel=1)

    n = await stream(dut, "CAT DOG CAT", pin=0)
    assert n == 2, f"WORD0 (CAT): saw {n}"
    n = await stream(dut, "CAT DOG CAT", pin=1)
    assert n == 1, f"WORD1 (DOG): saw {n}"