# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0


import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


async def load(dut, addr, value):
    dut.ui_in.value = value                  # character (or mask) on the data pins
    dut.uio_in.value = (addr << 1) | 1       # LOAD=1 on bit 0, ADDR on bits 4..1
    await ClockCycles(dut.clk, 1)            # one clock: the latch grabs it
    dut.uio_in.value = 0                     # LOAD back to 0


async def stream(dut, text):
    words = 0
    for ch in text + "   ":                  # the text, plus 3 trailing spaces
        dut.ui_in.value = ord(ch)            # ord("C") = 67, the ASCII code
        await ClockCycles(dut.clk, 1)        # one character per clock
        if int(dut.uo_out.value) & 1:        # WORD is pin uo_out[0]
            words += 1
    return words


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
    assert n == ..., f"saw {n}, expected ..."
